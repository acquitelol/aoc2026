# Setup

- The main idea is that you want to find the minimum number of instructions required to form a _"barcode"_ string, except that `?` can be any color.

The way my solution works is primarily based on this premise:

```rs
first := '?';

for j: u64 = i; j < s.len(); j += size {
    if s.get_unchecked(j) == '?' { continue; }
    if first == '?' { first = s.get_unchecked(j); }
    else if first != s.get_unchecked(j) { return false; }
}
```

There are 3 cases here:

1. The current color is `?`: This is a wildcard, you have no info so you can just skip it.
2. The `first` color hasn't been assigned yet when color is not `?`: Assign it to the current color.
3. A later position in the same slot has a known colour different from `first`: One instruction can't produce two colours, so this size is impossible.

Obviously, this cannot only be done for the first color, so this check is repeated for every slot `i` from `0` to `size - 1`:

```rs
fn repeats(char[] s, u64 size) -> bool {
    for i: u64 = 0; i < size; i += 1 {
        first := '?';

        for j: u64 = i; j < s.len(); j += size {
            if s.get_unchecked(j) == '?' { continue; }
            if first == '?' { first = s.get_unchecked(j); }
            else if first != s.get_unchecked(j) { return false; }
        }
    }

    return true;
}
```

Now, the simplest approach here is to brute-force it: try `size = 1, 2, 3, ...` and return the first one where `repeats(...)` is `true`:

```rs
fn min_instr(char[] s) -> u64 {
    for size: u64 = 1; size < s.len(); size += 1 {
        if repeats(s, size) { return size; }
    }

    return s.len();
}
```

so, given an example `o??v???y`, the reason why it requires 5 instructions to reproduce is because it checks:

1. `size = 1`. Within `repeats(...)`, `o` and `v` land in the same slot, so `1` instruction is impossible.
2. `size = 2`. Within `repeats(...)`, `v` and `y` land in the same slot, so `2` instructions are impossible.
3. `size = 3`. Within `repeats(...)`, `o` and `v` land in the same slot, so `3` instructions are impossible.
4. `size = 4`. Within `repeats(...)`, `v` and `y` land in the same slot, so `4` instructions are impossible.
5. Finally, at `size = 5`, nothing conflicts, and you can safely assume the number of instructions required is `5`. yay!

- Since you are searching for the _minimum_ length of instructions required, `s.len()` will _always_ at least be a correct length, worst case scenario, which means it doesn't need to be checked for correctness, it will always be a valid fallback.

# Part 1

- Find minimum number of instructions required per line.
- Sum minimum number of instructions.

# Part 2

- Concatenate all lines into one long string, and find the minimum number of instructions for that.

# Overall

- Simply collects each line while also maintaining a sum of minimum instructions for each line.
- Today's solution runs in O(n^2) time and O(n) space.
