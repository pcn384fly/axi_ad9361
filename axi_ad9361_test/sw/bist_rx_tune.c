/* RX LVDS BIST delay sweep for Zynq-7020 Linux.
 *
 * Every step waits 1 second so the same point can be watched in Vivado:
 * frame lock, adc_pn_data_pn and adc_pn_data_in.
 *
 *   ./bist_rx_tune                 0x006 = 0x00..0xFF, all 7 taps = 0..31
 *   ./bist_rx_tune --lane 5        move only RX_D[5], the other taps stay 0
 *   ./bist_rx_tune --reg006 0x12   keep 0x006 at 0x12 and sweep taps
 *
 * SPI registers live in the BRAM window at 0x43C00000.
 * axi_ad9361 lives at 0x43C30000. Tap values are 0..31.
 */

#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/mman.h>

#define BRAM_BASE   0x43C00000u
#define AXI_BASE    0x43C30000u
#define MAP_BYTES   0x00010000u

#define SPI_CTRL    0x0040u   /* word 0x10: bit0 read, bit1 write */
#define SPI_ADDR    0x0044u   /* word 0x11 */
#define SPI_WDATA   0x0048u   /* word 0x12 */
#define SPI_RDATA   0x0240u   /* word 0x90 */

#define ADC_RST     0x0040u
#define ADC_STATUS  0x005Cu
#define ADC_CH0     0x0400u
#define TAP_BASE    0x0800u
#define TAP_COUNT   7
#define TAP_MAX     31

static volatile uint32_t *bram;
static volatile uint32_t *axi;
static volatile sig_atomic_t stop_req;

static const char *tap_name[TAP_COUNT] = {
    "RX_D0", "RX_D1", "RX_D2", "RX_D3", "RX_D4", "RX_D5", "RX_FRAME"
};

static void on_sigint(int sig)
{
    (void)sig;
    stop_req = 1;
}

static void wr(volatile uint32_t *base, uint32_t off, uint32_t val)
{
    base[off >> 2] = val;
    (void)base[off >> 2];
}

static uint32_t rd(volatile uint32_t *base, uint32_t off)
{
    return base[off >> 2];
}

static void spi_pulse(uint32_t bit)
{
    wr(bram, SPI_CTRL, 0);
    usleep(1000);
    wr(bram, SPI_CTRL, bit);
    usleep(2000);
    wr(bram, SPI_CTRL, 0);
}

static void spi_write(uint32_t addr, uint32_t data)
{
    wr(bram, SPI_ADDR, addr & 0x3ffu);
    wr(bram, SPI_WDATA, data & 0xffu);
    spi_pulse(0x2);
}

static uint32_t spi_read(uint32_t addr)
{
    wr(bram, SPI_ADDR, addr & 0x3ffu);
    spi_pulse(0x1);
    return rd(bram, SPI_RDATA) & 0xffu;
}

static void *map_phys(int fd, uint32_t base)
{
    void *p = mmap(NULL, MAP_BYTES, PROT_READ | PROT_WRITE, MAP_SHARED, fd, base);
    if (p == MAP_FAILED) {
        fprintf(stderr, "mmap 0x%08x: %s\n", base, strerror(errno));
        return NULL;
    }
    return p;
}

static void setup_fpga(void)
{
    int ch;

    wr(axi, ADC_RST, 0x3);
    for (ch = 0; ch < 4; ch++)
        wr(axi, ADC_CH0 + (uint32_t)ch * 0x40u, 0x3);
}

static void set_taps(int lane, uint32_t tap)
{
    int i;

    if (lane < 0) {
        for (i = 0; i < TAP_COUNT; i++)
            wr(axi, TAP_BASE + (uint32_t)i * 4u, tap);
    } else {
        wr(axi, TAP_BASE + (uint32_t)lane * 4u, tap);
    }
}

static int parse_u32(const char *s, uint32_t *out)
{
    char *end = NULL;
    unsigned long v = strtoul(s, &end, 0);
    if (end == s || *end != '\0' || v > 0xfffffffful)
        return -1;
    *out = (uint32_t)v;
    return 0;
}

int main(int argc, char **argv)
{
    int fd;
    int lane = -1;
    int have_reg = 0;
    uint32_t fixed_reg = 0;
    uint32_t reg_lo = 0;
    uint32_t reg_hi = 0xff;
    uint32_t reg;
    uint32_t tap;
    uint32_t step = 0;
    uint32_t steps;
    uint32_t version;
    uint32_t rb;

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--lane") == 0 && i + 1 < argc) {
            lane = atoi(argv[++i]);
        } else if (strcmp(argv[i], "--reg006") == 0 && i + 1 < argc) {
            if (parse_u32(argv[++i], &fixed_reg) != 0 || fixed_reg > 0xffu) {
                fprintf(stderr, "bad --reg006\n");
                return 1;
            }
            have_reg = 1;
        } else {
            fprintf(stderr,
                    "usage: %s [--lane 0..6] [--reg006 0xNN]\n", argv[0]);
            return 1;
        }
    }
    if (lane < -1 || lane >= TAP_COUNT) {
        fprintf(stderr, "lane must be 0..6\n");
        return 1;
    }
    if (have_reg) {
        reg_lo = fixed_reg;
        reg_hi = fixed_reg;
    }

    fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd < 0) {
        fprintf(stderr, "open /dev/mem: %s\n", strerror(errno));
        return 1;
    }
    bram = map_phys(fd, BRAM_BASE);
    axi = map_phys(fd, AXI_BASE);
    if (bram == NULL || axi == NULL)
        return 1;

    signal(SIGINT, on_sigint);
    setvbuf(stdout, NULL, _IOLBF, 0);

    version = rd(axi, 0);
    printf("axi_ad9361 version 0x%08x (expect 0x000a0162)\n", version);

    setup_fpga();
    spi_write(0x3f4, 0x09);
    rb = spi_read(0x3f4);
    printf("AD9361 0x3F4 write 0x09, readback 0x%02x\n", rb);
    if (rb != 0x09u)
        printf("warning: 0x3F4 readback mismatch, SPI access did not stick\n");

    steps = (reg_hi - reg_lo + 1u) * (TAP_MAX + 1u);
    printf("sweep %u points, 1 s each, about %u min. Ctrl-C stops.\n",
           steps, steps / 60u);
    printf("taps: %s\n", lane < 0 ? "RX_D[5:0] and RX_FRAME together" : tap_name[lane]);

    for (reg = reg_lo; reg <= reg_hi && !stop_req; reg++) {
        spi_write(0x006, reg);
        rb = spi_read(0x006);
        for (tap = 0; tap <= TAP_MAX && !stop_req; tap++) {
            uint32_t status;
            set_taps(lane, tap);
            status = rd(axi, ADC_STATUS);
            step++;
            printf("%4u/%u  006=0x%02x (clk=%u data=%u, readback=0x%02x)  tap=0x%02x  lock=%u\n",
                   step, steps, reg, reg >> 4, reg & 0xfu, rb, tap, status & 1u);
            fflush(stdout);
            sleep(1);
        }
    }

    printf(stop_req ? "stopped\n" : "done\n");
    return 0;
}
