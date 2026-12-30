#!/usr/bin/env python3
"""Rebuild a raw image from an OTA's system.new.dat and system.transfer.list.

Usage: sdat2img.py <transfer.list> <new.dat> <output.img>
Handles full OTAs only (new, zero and erase commands).
"""
import sys

BLOCK = 4096


def ranges(text):
    nums = [int(n) for n in text.split(",")]
    if nums[0] != len(nums) - 1 or nums[0] % 2:
        sys.exit(f"bad range list: {text}")
    return list(zip(nums[1::2], nums[2::2]))


def main(transfer, data, output):
    with open(transfer) as f:
        lines = f.read().split("\n")
    version = int(lines[0])
    commands = lines[4 if version >= 2 else 2:]
    end = 0
    with open(data, "rb") as src, open(output, "wb") as out:
        for line in filter(None, commands):
            cmd, arg = line.split(" ", 1)
            if cmd not in ("new", "zero", "erase"):
                sys.exit(f"unsupported command (not a full OTA?): {cmd}")
            for first, last in ranges(arg):
                end = max(end, last)
                if cmd != "new":
                    continue
                out.seek(first * BLOCK)
                for _ in range(last - first):
                    chunk = src.read(BLOCK)
                    if len(chunk) != BLOCK:
                        sys.exit("data file is too short")
                    out.write(chunk)
        out.truncate(end * BLOCK)


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
