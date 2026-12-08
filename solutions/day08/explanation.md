# Explanation

For this solution, the generated string is enormous, and you need to narrow down only a small substring from it. I wrote today's in 2 different ways, both via finding the highest extension step needed for the entire password once, then working backwards from there, or finding the correct extension step separately for every character.

In this explanation, I will be discussing the latter, which uses [triangular numbers](https://en.wikipedia.org/wiki/Triangular_number).

---

The rule states that at step `n`:

1. Take `n` characters, starting at position `n` (where this is 1-based which really sucks and gave me an annoying bug)
2. Reverse those characters
3. Push them to the back of the string

By this rule, the string grows by `1 + 2 + 3 + ... + n`. The total number of characters added after `n` steps is actually in fact the triangular number `T_n = n(n + 1) / 2`. This is absolutely crucial to this solution.

---

```rs
fn day08::letter(i64 i, char[] seed) -> char {
    while i >= seed.len() {
        d := i - seed.len();
        root := (math::isqrt(1 + 8 * d) - 1) / 2;
        start := root * (root + 1) / 2;
        i = 2 * root - (d - start);
    }

    return seed[i];
}
```

This function basically tells you what a particular character in an arbitrarily extended string is based on the seed and index. Let me try to walk through how this works:

1. If `i` is less than the seed length, then you don't even need to calculate anything since you can just index the seed directly to get the character.
2. If not, then the character must've been extended to the string _eventually_.
3. `d := i - seed.len();` tells you how far past the seed your character lies.
4. You can actually use the triangular numbers, i.e `T_n = n(n + 1) / 2` to find which triangular number interval contains `d`.

- You want to find the largest integer such that `T_n <= d`.
  - `T_n <= d`
  - => `n(n + 1) / 2 <= d`
  - => `n(n + 1) <= 2d`
  - => `n^2 + n <= 2d`
  - => `n^2 + n - 2d <= 0`
- Solving for `n` here: `root = -1 + sqrt(8d + 1) / 2` ([relevant article](https://en.wikipedia.org/wiki/Triangular_number#Triangular_roots_and_tests_for_triangular_numbers)) (obviously you need an integer here so use `isqrt`).

Thats exactly what `start := root * (root + 1) / 2;` does.

5. `start := root * (root + 1) / 2;` calculates the `T_root` triangular number, which tells yuo where the current step happens within the generated section. As such `d - start` is the character's offset within that step.
6. `i = 2 * root - (d - start);` map the position back to the previous string.

- This is because, at step `n`, these characters: `S[n - 1], S[n], ..., S[2n - 2]` are pushed into it in reverse order, i.e `S[2n - 2], ..., S[n], S[n - 1]`.
- If you let `k = d - start`, then the offset within the original string is `(2n - 2) - k`. My solution actually does specifically `2 * root - k` since:
  - `n = root + 1`
  - `(2n - 2) - k`
  - `= 2(n - 1) - k`
  - `= 2[(root + 1) - 1] - k`
  - `= 2 * root - k`

7. Keep working backwards until the index is back within the bounds of the string.

---

# Solution

Now simply parse your input and take the password, since, just like yesterday, my solution for part 2 also works for part 1:

```rs
fn day08::password(char[] seed, i64 start, i64 length) {
    return (start - 1..start - 1 + length)
        .map_with(day08::char_at, seed)
        .collect().join("");
}

fn day08::solve(Iterator<char[], DoubleEnded> lines) {
    seed := lines.next()!.split_iter([' ']).skip(1).next()!;
    (start, length) := lines
        .map(fn: it.split_iter([' ']).skip(2).next()!.elements)
        .map(i64::parse).collect();

    return (
        day08::password(seed, start, length),
        day08::password(seed, start + 1e14, length)
    );
}
```

---

This runs in

```sh
Day 8 ran in 16.118479us (124335 attempts)
Day 8: Day::TupleStr((sgpnwrsgjdgpdrsg, wrrdpgjdnwgsgjdn))
```

Note: that is 16 _microseconds_ = 0.016ms.

---

Purely for the purpose of preservation, and because I solved part 1 of today in only 5 minutes, my initial naïve part 1 solution is:

```rs
fn day08::solve(string[] lines) {
    seed := lines[0].split(" ")[1];
    start := u64::parse(lines[1].split(" ")[2]);
    length := u64::parse(lines[2].split(" ")[2]);

    s := seed.clone();
    n := 1;

    while s.len() < start + length {
        sub := s.slice(n - 1, n - 1 + n);
        s <>= sub.iter().rev().collect().elements;
        n += 1;
    }

    $dbg(s.slice(start - 1, start - 1 + length));
    return #[0u64, 0];
}
```
