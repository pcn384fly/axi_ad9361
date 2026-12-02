/* AD9361 TX -> RX data port loopback test for Zynq-7020 Linux.
 *
 * The FPGA sends its own PN on all four TX channels. The AD9361 loops the
 * TX data port back onto the RX data port (SPI 0x3F5 bit0), and the four
 * RX monitors in axi_ad9361 check the same PN.
 *
 *   ./bist_loopback            enable loopback, print status every second
 *   ./bist_loopback -t 30      monitor for 30 seconds (0 = until Ctrl-C)
 *   ./bist_loopback --off      disable loopback and the FPGA PN
 *   ./bist_loopback --sweep    for every 0x006 value, sweep 0x007 and print
 *                              a 16x16 pass table; all 256 tables are also
 *                              written to /tmp/bist_loopback_sweep_<time>.txt
 *   ./bist_loopback --sweep --reg006 0x12 -d 20
 *                              one table at 0x006 = 0x12, 20 ms per point
 *
 * SPI registers live in the BRAM window at 0x43C00000.
 * axi_ad9361 lives at 0x43C30000.
 */

#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <sys/mman.h>

#define BRAM_BASE      0x43C00000u
#define AXI_BASE       0x43C30000u
#define MAP_BYTES      0x00010000u

#define SPI_CTRL       0x0040u   /* word 0x10: bit0 read, bit1 write */
#define SPI_ADDR       0x0044u   /* word 0x11 */
#define SPI_WDATA      0x0048u   /* word 0x12 */
#define IO_CTRL        0x0080u   /* word 0x20: bit0 TXNRX, bit1 ENABLE */
#define SPI_RDATA      0x0240u   /* word 0x90 */

#define ADC_RST        0x0040u
#define ADC_STATUS     0x005Cu
#define ADC_CH(ch)     (0x0400u + (uint32_t)(ch) * 0x40u)
#define DAC_RST        0x4040u
#define DAC_SYNC       0x4044u
#define DAC_RATE       0x404Cu
#define DAC_CH(ch)     (0x4400u + (uint32_t)(ch) * 0x40u)

#define AD_RX_DELAY    0x006u    /* [7:4] RX clock delay, [3:0] RX data delay */
#define AD_TX_DELAY    0x007u    /* [7:4] FB clock delay, [3:0] TX data delay */
#define AD_BIST_CFG    0x3F4u
#define AD_LOOP_CFG    0x3F5u
#define AD_ENSM_STATE  0x017u
#define ENSM_FDD       0xAu

static volatile uint32_t *bram;
static volatile uint32_t *axi;
static volatile sig_atomic_t stop_req;

static const char *pn_name[4] = { "PN9", "PN11", "PN15", "PN20" };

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

/* Every configuration write goes through set_reg()/set_spi() so that
 * dump_regs() can list what was written and what reads back now.
 * A second write to the same address replaces the earlier entry. */
#define REG_LOG_MAX 32

enum reg_bus { BUS_BRAM, BUS_AXI, BUS_SPI };

struct reg_log {
    enum reg_bus bus;
    uint32_t     off;
    uint32_t     val;
    const char  *name;
};

static struct reg_log reg_log[REG_LOG_MAX];
static int reg_log_n;

static void log_write(enum reg_bus bus, uint32_t off, uint32_t val, const char *name)
{
    int i;

    for (i = 0; i < reg_log_n; i++) {
        if (reg_log[i].bus == bus && reg_log[i].off == off) {
            reg_log[i].val = val;
            reg_log[i].name = name;
            return;
        }
    }
    if (reg_log_n < REG_LOG_MAX) {
        reg_log[reg_log_n].bus = bus;
        reg_log[reg_log_n].off = off;
        reg_log[reg_log_n].val = val;
        reg_log[reg_log_n].name = name;
        reg_log_n++;
    }
}

static void set_reg(enum reg_bus bus, uint32_t off, uint32_t val, const char *name)
{
    wr(bus == BUS_BRAM ? bram : axi, off, val);
    log_write(bus, off, val, name);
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

static void set_spi(uint32_t addr, uint32_t data, const char *name)
{
    spi_write(addr, data);
    log_write(BUS_SPI, addr, data, name);
}

static void dump_regs(void)
{
    static const char *bus_name[] = { "BRAM", "AXI", "SPI" };
    int i;

    printf("\n%-4s  %-10s  %-10s  %-10s  %s\n",
           "bus", "address", "written", "readback", "register");
    for (i = 0; i < reg_log_n; i++) {
        const struct reg_log *r = &reg_log[i];
        uint32_t addr;
        uint32_t rb;

        switch (r->bus) {
        case BUS_BRAM:
            addr = BRAM_BASE + r->off;
            rb = rd(bram, r->off);
            break;
        case BUS_AXI:
            addr = AXI_BASE + r->off;
            rb = rd(axi, r->off);
            break;
        default:
            addr = r->off;
            rb = spi_read(r->off);
            break;
        }
        printf("%-4s  0x%08x  0x%08x  0x%08x  %s\n",
               bus_name[r->bus], addr, r->val, rb, r->name);
    }
    printf("\n");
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

/* up_xfer_status ORs adc_pn_err over 64 adc_clk cycles, then synchronizes
 * it onto up_clk. 1 ms covers that path whenever DATA_CLK is running. */
#define PN_DRAIN_US 1000

static void clear_pn_status(void)
{
    int ch;

    for (ch = 0; ch < 4; ch++)
        wr(axi, ADC_CH(ch) + 0x4u, 0x6);
}

/* A clear is ignored on a cycle where the transferred err/oos level is
 * still 1. Wait for that level to fall, then clear again so the window
 * does not inherit an error from the previous point. */
static void clear_pn_status_settled(void)
{
    clear_pn_status();
    usleep(PN_DRAIN_US);
    clear_pn_status();
}

static void select_rx_pn(uint32_t ctrl)
{
    int ch;

    for (ch = 0; ch < 4; ch++)
        wr(axi, ADC_CH(ch), ctrl);
}

/* The loopback carries the FPGA PN. Selecting the device PN makes every
 * channel mismatch, so oos sticks within a millisecond — but only if
 * adc_pn_valid_in is pulsing. With valid held 0 the flags stay 0 and a
 * clean status would otherwise be reported as aligned. */
static int pn_monitor_live(void)
{
    int ch;
    int live = 1;

    clear_pn_status();
    select_rx_pn(0x3u);
    usleep(1000);
    for (ch = 0; ch < 4; ch++) {
        if ((rd(axi, ADC_CH(ch) + 0x4u) & 0x2u) == 0)
            live = 0;
    }
    select_rx_pn(0x401u);
    return live;
}

static int print_status(void)
{
    uint32_t common = rd(axi, ADC_STATUS);
    uint32_t oos[4];
    uint32_t err[4];
    int lock;
    int ok;
    int ch;

    for (ch = 0; ch < 4; ch++) {
        uint32_t s = rd(axi, ADC_CH(ch) + 0x4u);
        oos[ch] = (s >> 1) & 1u;
        err[ch] = (s >> 2) & 1u;
    }
    /* A pulse just before this read is still in the 64-cycle OR window.
     * The second sample is one drain later, so it has reached the sticky bit. */
    usleep(PN_DRAIN_US);
    lock = ((common & 1u) != 0) && ((rd(axi, ADC_STATUS) & 1u) != 0);
    for (ch = 0; ch < 4; ch++) {
        uint32_t s = rd(axi, ADC_CH(ch) + 0x4u);
        oos[ch] |= (s >> 1) & 1u;
        err[ch] |= (s >> 2) & 1u;
    }

    ok = lock;
    printf("0x5C=0x%02x lock=%u |", common, lock);
    for (ch = 0; ch < 4; ch++) {
        printf(" ch%d(%s) oos=%u err=%u |", ch, pn_name[ch], oos[ch], err[ch]);
        if (oos[ch] || err[ch])
            ok = 0;
    }
    if (ok && !pn_monitor_live()) {
        ok = 0;
        printf(" no adc_pn_valid_in |");
    }
    printf(" %s\n", ok ? "PASS" : "FAIL");
    return ok;
}

static int pn_aligned(void)
{
    int ch;

    if ((rd(axi, ADC_STATUS) & 1u) == 0)
        return 0;
    for (ch = 0; ch < 4; ch++) {
        if (rd(axi, ADC_CH(ch) + 0x4u) & 0x6u)
            return 0;
    }
    return 1;
}

/* An err pulse earlier than the first sample is visible in at least one of
 * the two reads: either it has already stuck, or it sticks during the drain
 * before the second read. */
static int pn_window_clean(void)
{
    int clean = pn_aligned();

    usleep(PN_DRAIN_US);
    if (!pn_aligned())
        clean = 0;
    return clean;
}

/* Settle after a delay change, then require a clean dwell window. A window
 * with oos and err both clear is a pass only when the monitors were actually
 * comparing samples. pn_monitor_live() fails the point if valid stayed 0. */
static int check_aligned(unsigned dwell_ms)
{
    usleep(dwell_ms * 1000u);
    clear_pn_status_settled();
    usleep(dwell_ms * 1000u);
    if (!pn_window_clean())
        return 0;
    return pn_monitor_live();
}

static void print_table(FILE *out, uint32_t reg006, const uint8_t pass[256])
{
    int row;
    int col;
    int total = 0;

    for (row = 0; row < 256; row++)
        total += pass[row];

    fprintf(out, "\n0x006 = 0x%02x (RX clk %u, RX data %u)   pass %d/256\n",
            reg006, reg006 >> 4, reg006 & 0xfu, total);
    fprintf(out, "0x007 ");
    for (col = 0; col < 16; col++)
        fprintf(out, " _%X", col);
    fprintf(out, "   column = 0x007[3:0] TX data delay\n");
    for (row = 0; row < 16; row++) {
        fprintf(out, "  %X_  ", row);
        for (col = 0; col < 16; col++)
            fprintf(out, "  %c", pass[row * 16 + col] ? 'P' : ' ');
        fprintf(out, "%s\n", row == 0 ? "   row = 0x007[7:4] FB clk delay" : "");
    }
    fflush(out);
}

/* A full 0x006 sweep also writes every table to /tmp, so the run can be
 * read back later. The file is flushed after each table and keeps the
 * finished tables if the sweep is stopped with Ctrl-C. */
static FILE *open_sweep_file(char *path, size_t len)
{
    time_t now = time(NULL);
    struct tm tm;
    FILE *f;

    localtime_r(&now, &tm);
    strftime(path, len, "/tmp/bist_loopback_sweep_%Y%m%d_%H%M%S.txt", &tm);
    f = fopen(path, "w");
    if (f == NULL)
        fprintf(stderr, "open %s: %s\n", path, strerror(errno));
    return f;
}

static void sweep_delays(uint32_t lo006, uint32_t hi006, unsigned dwell_ms)
{
    uint8_t pass[256];
    uint32_t save006 = spi_read(AD_RX_DELAY);
    uint32_t save007 = spi_read(AD_TX_DELAY);
    uint32_t r6;
    uint32_t r7;
    char path[64];
    FILE *log = NULL;

    if (lo006 != hi006) {
        log = open_sweep_file(path, sizeof(path));
        if (log != NULL) {
            printf("writing all tables to %s\n", path);
            fprintf(log, "AD9361 TX->RX loopback sweep\n");
            fprintf(log, "0x006 0x%02x..0x%02x, 0x007 0x00..0xff, %u ms settle + %u ms check\n",
                    lo006, hi006, dwell_ms, dwell_ms);
            fprintf(log, "P = frame locked, adc_pn_valid_in running, all four PN monitors clean\n");
            fflush(log);
        }
    }

    printf("sweep 0x006 0x%02x..0x%02x, 0x007 0x00..0xff, %u ms settle + %u ms check\n",
           lo006, hi006, dwell_ms, dwell_ms);
    printf("P requires frame lock, adc_pn_valid_in running, and all four monitors clean\n");
    printf("start values 0x006=0x%02x 0x007=0x%02x\n", save006, save007);

    for (r6 = lo006; r6 <= hi006 && !stop_req; r6++) {
        spi_write(AD_RX_DELAY, r6);
        memset(pass, 0, sizeof(pass));
        for (r7 = 0; r7 < 256 && !stop_req; r7++) {
            spi_write(AD_TX_DELAY, r7);
            pass[r7] = (uint8_t)check_aligned(dwell_ms);
        }
        if (stop_req)
            break;
        print_table(stdout, r6, pass);
        if (log != NULL)
            print_table(log, r6, pass);
    }

    spi_write(AD_RX_DELAY, save006);
    spi_write(AD_TX_DELAY, save007);
    printf("\n%srestored 0x006=0x%02x 0x007=0x%02x\n",
           stop_req ? "stopped, " : "", spi_read(AD_RX_DELAY), spi_read(AD_TX_DELAY));
    if (log != NULL) {
        fprintf(log, "\n%s\n", stop_req ? "stopped before the last table" : "done");
        fclose(log);
        printf("tables saved in %s\n", path);
    }
}

static const char *dac_pn_name[4] = {
    "DAC ch0 pn_enb", "DAC ch1 pn_enb", "DAC ch2 pn_enb", "DAC ch3 pn_enb"
};
static const char *adc_ctrl_name[4] = {
    "ADC ch0 control", "ADC ch1 control", "ADC ch2 control", "ADC ch3 control"
};

static void loopback_off(void)
{
    int ch;

    set_spi(AD_LOOP_CFG, 0x00, "AD9361 0x3F5 loopback off");
    for (ch = 0; ch < 4; ch++) {
        set_reg(BUS_AXI, DAC_CH(ch) + 0x14u, 0x0, dac_pn_name[ch]);
        set_reg(BUS_AXI, ADC_CH(ch), 0x1, adc_ctrl_name[ch]);
    }
    dump_regs();
    printf("loopback disabled, DAC PN off\n");
}

int main(int argc, char **argv)
{
    int fd;
    int off = 0;
    int sweep = 0;
    long seconds = 0;
    long n;
    int ch;
    long reg006 = -1;
    long dwell_ms = 10;
    uint32_t io;
    uint32_t ensm;

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--off") == 0) {
            off = 1;
        } else if (strcmp(argv[i], "--sweep") == 0) {
            sweep = 1;
        } else if (strcmp(argv[i], "--reg006") == 0 && i + 1 < argc) {
            reg006 = strtol(argv[++i], NULL, 0);
        } else if (strcmp(argv[i], "-d") == 0 && i + 1 < argc) {
            dwell_ms = strtol(argv[++i], NULL, 0);
        } else if (strcmp(argv[i], "-t") == 0 && i + 1 < argc) {
            seconds = strtol(argv[++i], NULL, 0);
        } else {
            fprintf(stderr,
                    "usage: %s [-t seconds] [--off] [--sweep [--reg006 0xNN] [-d ms]]\n",
                    argv[0]);
            return 1;
        }
    }
    if (reg006 > 0xff || dwell_ms < 1 || dwell_ms > 10000) {
        fprintf(stderr, "--reg006 must be 0x00..0xff, -d must be 1..10000\n");
        return 1;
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

    printf("axi_ad9361 version 0x%08x (expect 0x000a0162)\n", rd(axi, 0));

    if (off) {
        loopback_off();
        return 0;
    }

    /* AD9361: ENSM in FDD so both data ports run, BIST generator off,
     * TX data port looped back onto the RX data port. */
    io = rd(bram, IO_CTRL) & 0xffffu;
    set_reg(BUS_BRAM, IO_CTRL, io | 0x3u, "IO_CTRL ENABLE=1 TXNRX=1");
    usleep(10000);

    set_spi(AD_BIST_CFG, 0x00, "AD9361 0x3F4 BIST off");
    set_spi(AD_LOOP_CFG, 0x01, "AD9361 0x3F5 TX->RX loopback");

    /* axi_ad9361: release resets, 2R2T rate, PN on every DAC channel,
     * RX monitors on the FPGA PN, then start the generators together. */
    set_reg(BUS_AXI, ADC_RST, 0x3, "ADC common reset release");
    set_reg(BUS_AXI, DAC_RST, 0x3, "DAC common reset release");
    set_reg(BUS_AXI, DAC_RATE, 0x3, "DAC datarate (2R2T)");
    for (ch = 0; ch < 4; ch++) {
        set_reg(BUS_AXI, DAC_CH(ch) + 0x14u, 0x1, dac_pn_name[ch]);
        set_reg(BUS_AXI, ADC_CH(ch), 0x401, adc_ctrl_name[ch]);
    }
    usleep(1000);
    set_reg(BUS_AXI, DAC_SYNC, 0x1, "DAC sync (self-clearing)");

    usleep(100000);
    clear_pn_status();
    usleep(100000);

    dump_regs();

    ensm = spi_read(AD_ENSM_STATE) & 0xfu;
    printf("AD9361 ENSM state 0x%x%s\n", ensm,
           ensm == ENSM_FDD ? " (FDD)" : "  <-- not FDD, loopback needs FDD");
    for (ch = 0; ch < 4; ch++) {
        uint32_t sel = rd(axi, DAC_CH(ch) + 0x18u) & 0xfu;
        printf("DAC ch%d data_sel=0x%x%s\n", ch, sel, sel == 0x9u ? "" : "  <-- expect 0x9");
    }

    if (sweep) {
        if (reg006 >= 0)
            sweep_delays((uint32_t)reg006, (uint32_t)reg006, (unsigned)dwell_ms);
        else
            sweep_delays(0x00, 0xff, (unsigned)dwell_ms);
        printf("loopback left enabled. Run with --off to disable.\n");
        return 0;
    }

    printf("monitoring %s, status cleared before each read\n",
           seconds > 0 ? "for the given time" : "until Ctrl-C");
    for (n = 0; !stop_req && (seconds <= 0 || n < seconds); n++) {
        printf("[%4ld s] ", n);
        print_status();
        clear_pn_status_settled();
        sleep(1);
    }

    printf("loopback left enabled. Run with --off to disable.\n");
    return 0;
}
