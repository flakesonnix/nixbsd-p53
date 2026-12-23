#!/usr/local/bin/env python3
"""FreeBSD port of dotfiles pkgs/dwl-scroll/status.py (dwlb metrics).

Linux /proc + /sys replaced by sysctl:
  CPU time   kern.cp_times        RAM        hw.physmem + vm.stats.vm.v_*_count
  Battery    hw.acpi.battery.*    CPU temp   dev.cpu.*.temperature (coretemp)
  GPU temp   n/a (without nvidia-smi) or nvidia-smi if present
Unknown values -> "n/a", as in the original. No shell eval, no IPC needed.
"""
import argparse
import os
from pathlib import Path
import subprocess
import time

ICONS = {
    "battery": ("\uf244", "\uf243", "\uf242", "\uf241", "\uf240"),
    "charging": "\uf0e7",
    "cpu": "\uf2db",
    "temperature": "\uf2c9",
    "ram": "\U000f035b",
    "gpu": "\uf108",
}


def sysctl(name):
    try:
        r = subprocess.run(["sysctl", "-n", name], capture_output=True,
                           text=True, timeout=2, check=False)
        return r.stdout.strip() if r.returncode == 0 else ""
    except (OSError, UnicodeError, subprocess.TimeoutExpired):
        return ""


def sysctl_int(name):
    try:
        return int(sysctl(name))
    except ValueError:
        return None


def run_text(args):
    try:
        result = subprocess.run(args, capture_output=True, text=True,
                                timeout=2, check=False,
                                env={**os.environ, "LC_ALL": "C"})
        return result.stdout.strip() if result.returncode == 0 else ""
    except (OSError, UnicodeError, subprocess.TimeoutExpired):
        return ""


class Metrics:
    def __init__(self, nvidia_smi=None, sysctl_fn=sysctl, runner=run_text):
        self.sysctl = sysctl_fn
        self.nvidia_smi = nvidia_smi
        self.runner = runner
        self.previous_cpu = self.cpu_sample()

    def cpu_sample(self):
        # kern.cp_times: user nice sys interrupt idle (summed over CPUs)
        try:
            fields = [int(v) for v in self.sysctl("kern.cp_times").split()]
        except ValueError:
            return None
        if len(fields) < 5:
            return None
        return sum(fields[:5]), fields[4]  # total, idle

    def cpu_usage(self):
        current, previous = self.cpu_sample(), self.previous_cpu
        self.previous_cpu = current
        if current is None or previous is None:
            return "n/a"
        total, idle = current[0] - previous[0], current[1] - previous[1]
        if total <= 0:
            return "0%"
        used = max(0.0, min(100.0, 100 * (total - idle) / total))
        return f"{used:.0f}%"

    def memory(self):
        total = sysctl_int("hw.physmem")
        page = sysctl_int("hw.pagesize") or 4096
        free = sysctl_int("vm.stats.vm.v_free_count")
        inactive = sysctl_int("vm.stats.vm.v_inactive_count") or 0
        cache = sysctl_int("vm.stats.vm.v_cache_count") or 0
        if not total or free is None:
            return f"{ICONS['ram']} n/a"
        avail = (free + inactive + cache) * page
        used = max(0, total - avail)
        return f"{ICONS['ram']} {used / 1e9:.1f} GB"

    def battery(self):
        life = sysctl_int("hw.acpi.battery.life")
        if life is None or not 0 <= life <= 100:
            return f"{ICONS['battery'][0]} n/a"
        icon = ICONS["battery"][min(4, int((life + 10) / 25))]
        # 1=discharging, 2=charging (FreeBSD hw.acpi.battery.state)
        suffix = " " + ICONS["charging"] if sysctl_int("hw.acpi.battery.state") == 2 else ""
        return f"{icon} {life}%{suffix}"

    def cpu_temperature(self):
        values = []
        for i in range(32):
            out = self.sysctl(f"dev.cpu.{i}.temperature")
            if not out:
                break
            try:
                values.append(float(out.rstrip("C")))
            except ValueError:
                pass
        return f"{max(values):.0f}°C" if values else "n/a"

    def gpu_temperature(self):
        if self.nvidia_smi:
            output = self.runner([
                self.nvidia_smi,
                "--query-gpu=temperature.gpu", "--format=csv,noheader,nounits",
            ])
            vals = []
            for line in output.splitlines():
                try:
                    v = float(line)
                    if 0 < v < 150:
                        vals.append(v)
                except ValueError:
                    pass
            if vals:
                return f"{ICONS['gpu']} {max(vals):.0f}°C"
        return f"{ICONS['gpu']} n/a"

    def status(self):
        return " | ".join([
            self.battery(),
            f"{ICONS['cpu']} {self.cpu_usage()} {ICONS['temperature']} {self.cpu_temperature()}",
            self.memory(), self.gpu_temperature(),
        ])


def right_padding(busctl, runner=run_text):
    """Space for tray icon + clock at the right edge (as in the Linux original)."""
    output = runner([
        busctl, "--user", "get-property", "org.kde.StatusNotifierWatcher",
        "/StatusNotifierWatcher", "org.kde.StatusNotifierWatcher",
        "RegisteredStatusNotifierItems",
    ])
    try:
        fields = output.split()
        count = int(fields[1]) if fields[0] == "as" else 1
        count = max(0, min(16, count))
    except (IndexError, ValueError):
        count = 1
    return " " * (12 + 4 * count)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dwlb", required=True)
    parser.add_argument("--nvidia-smi")
    parser.add_argument("--busctl", default="busctl")
    parser.add_argument("--interval", type=float, default=2)
    parser.add_argument("--once", action="store_true")
    args = parser.parse_args()
    if args.interval <= 0:
        parser.error("--interval must be positive")
    metrics = Metrics(nvidia_smi=args.nvidia_smi)
    while True:
        status = metrics.status()
        if args.once:
            print(status)
            return
        runtime = Path(os.environ.get("XDG_RUNTIME_DIR", "/nonexistent")) / "dwlb"
        if any(p.is_socket() for p in runtime.glob("dwlb-*")):
            run_text([args.dwlb, "-status", "all", status + right_padding(args.busctl)])
        time.sleep(args.interval)


if __name__ == "__main__":
    main()
