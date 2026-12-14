#!/usr/bin/env python3
"""Packs ICU's word lists into .hbwords files, which harfbuzz_words_add reads:
    python tools/make_words.py <folder with thaidict.txt ...> <output folder>
Words that end alike share their endings, so a list becomes about a tenth as large. Format: hb_unicode.cpp."""
import pathlib
import struct
import sys

SCRIPTS = {"thai": (0x0E00, 0x0E7F), "lao": (0x0E80, 0x0EFF), "burmese": (0x1000, 0x109F), "khmer": (0x1780, 0x17FF)}


def words_of(path, low, high):
    words, left_out = set(), 0
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        word = line.split("#")[0].split("\t")[0].strip()
        if not word:
            continue
        if all(low <= ord(c) <= high for c in word):
            words.add(word)
        else:
            left_out += 1
    return sorted(words), left_out


def pack(words, low):
    # A tree of letters, from the end: equal nodes become one. Node = tuple of (letter, ends a word, child number)
    nodes, numbers = [], {}

    def finish(children):
        key = tuple(children)
        if key not in numbers:
            numbers[key] = len(nodes)
            nodes.append(key)
        return numbers[key]

    stack = [[]]  # the open nodes along the last word: lists of [letter, ends, child]
    last = ""
    for word in words:
        same = 0
        while same < min(len(word), len(last)) and word[same] == last[same]:
            same += 1
        while len(stack) - 1 > same:
            children = stack.pop()
            stack[-1][-1][2] = finish(map(tuple, children)) if children else -1
        for c in word[same:]:
            stack[-1].append([ord(c) - low, False, -1])
            stack.append([])
        stack[len(word) - 1][-1][1] = True
        last = word
    while len(stack) > 1:
        children = stack.pop()
        stack[-1][-1][2] = finish(map(tuple, children)) if children else -1
    root = [tuple(c) for c in stack[0]]
    # Where each node starts: the root is at 0, so 0 can mean "no children"
    start, at = {}, len(root)
    for i, node in enumerate(nodes):
        start[i] = at
        at += len(node)
    assert at < 1 << 20, "the list is too long for the format"
    out = []
    for node in [root] + nodes:
        for i, (letter, ends, child) in enumerate(node):
            out.append(letter | (0x400 if i + 1 == len(node) else 0) | (0x800 if ends else 0) | (start[child] << 12 if child >= 0 else 0))
    return out


def main():
    source, target = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    target.mkdir(parents=True, exist_ok=True)
    for name, (low, high) in SCRIPTS.items():
        words, left_out = words_of(source / f"{name}dict.txt", low, high)
        edges = pack(words, low)
        data = b"HBW1" + struct.pack("<3I", low, high, len(edges)) + struct.pack(f"<{len(edges)}I", *edges)
        (target / f"{name}.hbwords").write_bytes(data)
        print(f"{name}: {len(words)} words ({left_out} with other characters left out), {len(data)} bytes")


main()
