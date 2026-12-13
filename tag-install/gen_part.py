#!/usr/bin/env python3
import argparse
import os
import sys

def total_sectors(disk):
    name = os.path.basename(disk.rstrip("/"))
    try:
        with open(f"/sys/block/{name}/size") as f:
            return int(f.read().strip())
    except OSError as e:
        sys.exit(f"cannot read /sys/block/{name}/size: {e}")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("disk", help="target disk, e.g. /dev/nvme0n1")
    ap.add_argument("-o", "--output", default="part.sfdisk")
    args = ap.parse_args()

    sec = 512
    last_lba = total_sectors(args.disk)
    gib_to_sec = 1024 * 1024 * 1024 // sec
    mib_to_sec = 1024 * 1024 // sec

    p1_start = 2048
    p1_size = 36 * mib_to_sec
    p2_start = p1_start + p1_size

    span = last_lba - p2_start
    print(f"{last_lba} - {p2_start} = {span}")
    p3_size = ((span // gib_to_sec) - 2) * gib_to_sec
    p3_start = (last_lba - p3_size) // mib_to_sec * mib_to_sec
    if p3_size <= 0:
        sys.exit("disk too small")

    p2_size = (last_lba - p3_size - p2_start) // mib_to_sec * mib_to_sec
    print(f"{p2_size} = {last_lba} - {p3_size} - {p2_start}")
    if p2_size <= 0:
        sys.exit("invalid p2 size")

    suffix = "p" if args.disk[-1].isdigit() else ""
    d = args.disk

    content = f"""label: gpt
unit: sectors
sector-size: 512

{d}{suffix}1 : start={p1_start}, size={p1_size}, type=C12A7328-F81F-11D2-BA4B-00A0C93EC93B
{d}{suffix}2 : start={p2_start}, size={p2_size}, type=BC13C2FF-59E6-4262-A352-B275FD6F7172
{d}{suffix}3 : start={p3_start}, type=0FC63DAF-8483-4772-8E79-3D69D8477DE4
"""

    with open(args.output, "w") as f:
        f.write(content)

    print(f"write to {args.output}")
    print(f"p1: {p1_start} + {p1_size} = {p1_start+p1_size}")
    print(f"p2: {p2_start} + {p2_size} = {p2_start+p2_size}")
    print(f"p3: {p3_start} + {p3_size} = {p3_start+p3_size}")

if __name__ == "__main__":
    main()
