# Part 1

I originally set up this problem using an iterative approach, where passes are made over the nodes repeatedly solving it until `SHOVEL` is within the nodes or no progrees has been made.

That is outlined here, but at the current point in time, my part 2 solution integrates part 1 within it.

```rs
use std/prelude;
use ../aoc;

namespace day07;
global pub;

fn day07::solve(string[] lines) {
    nodes := HashMap::new<string, (i64, i64)>();
    instructions := []string[];

    for line in lines.filter(fn: it != "").map(fn: it.split(" ")) {
        if line.is_empty() {
            continue;
        }

        name := line[0];

        if line[2] == "at" {
            (a, b) := line[3].split(",").map(i64::parse);
            nodes[name] = (a, b);
        } else {
            instructions.push(line);
        }
    }

    $dbg(nodes, instructions);

    while !nodes.contains_key("SHOVEL") {
        progress := false;

        for line in instructions {
            name := line[0];

            if nodes.contains_key(name) {
                continue;
            }

            if line[2] == "between" {
                a := line[3];
                b := line[5];

                if nodes.contains_key(a) && nodes.contains_key(b) {
                    p := nodes[a];
                    q := nodes[b];

                    nodes[name] = (
                        (p.x + q.x) / 2,
                        (p.y + q.y) / 2
                    );

                    progress = true;
                }
            } else {
                other := line[4];

                if !nodes.contains_key(other) {
                    continue;
                }

                (line_a, line_b) := line[2].split(",");

                offset_a := line_a[0];
                offset_b := line_b[0];

                num_a := i64::parse(line_a.slice(1, line_a.len()));
                num_b := i64::parse(line_b.slice(1, line_b.len()));

                num_a = offset_a == '+' ? num_a : -num_a;
                num_b = offset_b == '+' ? num_b : -num_b;

                parsed := nodes[other];

                nodes[name] = (
                    parsed.x + num_a,
                    parsed.y + num_b
                );

                progress = true;
            }
        }

        if !progress {
            break;
        }
    }

    $dbg(nodes["SHOVEL"]);
    return #[0u64, 0u64];
}

fn day07::main() -> Day {
    return Day::Static(day07::solve(#embed("input.txt").split("\n")));
}
```

Note: This algorithm is naïve by design and only here to show what my initial part 1 solution was, since I solve part 1 and 2 together.

# Part 2

Today's part 2 was on par with Day 6 part 2 in terms of difficulty, though fortunately not impossible if you know linear algebra. The way I did this one is primarily [forward guassian elimination on a sparse input](https://injuly.in/blog/gaussian-elimination/index.html).

---

In summary, I do:

1. Parse the input into a sparse array of augmented equations
2. Build occurence lists and count unresolved variables in each equation
3. Singleton propagation to solve equations with one unknown and eliminate it everywhere
4. Forward gaussian elimination
5. Read the values for `SHOVEL` and `X`

---

You can find that:

- Every location represents a 2D vector `pos(A) = (A_x, A_y)`
- You can represent each instruction as an equation of the form `sum_i of c_i * pos(i) = (r_x, r_y)`

For example,

- `A is at 10,20` => `A = (10, 20)`
- `B is +3,-4 from A` => `B - A = (3, -4)`
- `C is between A and B` => `2C - A - B = (0, 0)`

In fact, these are the only kinds of equations you need to solve.

## 1. Parsing the input

My implementation looks something along the lines of:

```rs
fn day07::parse(Iterator<string, DoubleEnded> lines) -> HashMap<u64, f64> *[] {
    eqs := Array::with_capacity<HashMap<u64, f64> *>(1_000);

    for line in lines.map(fn: it.split(" ")) {
        row := HashMap::new<u64, f64>();
        name := day07::interner.intern(line[0]);

        if line[2] == "between" {
            day07::add(row, name, 2.0);
            [3, 5].iter().map_with(fn: day07::interner.intern(x1[it]), line)
                .for_each_with(fn: day07::add(x1, it, -1), row);
        } else {
            from := line[3] == "from";
            day07::add(row, name, 1.0);
            if from { day07::add(row, day07::interner.intern(line[4]), -1.0); }
            parts := line[3 - from].split_iter(",").map(f64::parse);
            day07::xy.iter().zip(parts).for_each_with(fn: x1[it.x] = it.y, row);
        }

        eqs.push(row);
    }

    return eqs;
}
```

This is heavily condensed, but the gist of it is that the input is parsed, line by line, into a map of locations as well as the RHS, represented as `#x` and `#y`:

```rs
let day07::x = day07::interner.intern("#x");
let day07::y = day07::interner.intern("#y");
```

For each line, the input is structured in 3 different ways. It is either:

- `XXXX is at A,B`
- `XXXX is +A,-B from YYYY`
- `XXXX is between YYYY and ZZZZ`

---

For the case where `XXXX is between YYYY and ZZZZ`:

```rs
day07::add(row, name, 2.0);
[3, 5].iter().map_with(fn: day07::interner.intern(x1[it]), line)
    .for_each_with(fn: day07::add(x1, it, -1), row);
```

This essentially builds `2C - A - B = 0`.

---

For absolute and relative instructions in the form `XXXX is at A,B` and `XXXX is +A,-B from YYYY`:

```rs
from := line[3] == "from";
day07::add(row, name, 1.0);
if from { day07::add(row, day07::interner.intern(line[4]), -1.0); }
parts := line[3 - from].split_iter(",").map(f64::parse);
day07::xy.iter().zip(parts).for_each_with(fn: x1[it.x] = it.y, row);
```

This builds either `A = (x, y)` or `B - A = (dx, dy)`.

---

Note: I don't keep a seperate collection for the RHS `x` and `y`, I write them directly into the equation as the interned `#x` and `#y` mentioned earlier.

The result is an array of sparse equations.

## 2. Build occurence lists

### 2.1 Finding unresolved variables

```rs
fn day07::vars<Row>(Row row) {
    return row.keys().filter_with(fn: it != day07::x && it != day07::y
        && math::abs(x1.get_unchecked(it)) > 1e-6, row);
}
```

This returns the location variables that still have nonzero coefficients. Why do you care about this? Well, any which do are locations that the equation still depends on. As you may notice, the two RHS keys `#x` and `#y` mentioned earlier are excluded since they're not locations.

### 2.2 Pivoting

```rs
fn day07::pivot<Row>(Row row, Row[] rows) {
    p := day07::vars(row).next()!;
    c := row.get_unchecked(p);
    for k in row.keys() { row[k] /= c; }
    rows[p] = row;
    return p;
}
```

This selects a pivot variable and normalizes its coeff to 1. For example, the equation `{ A = 2, B = -1, #x = 10, #y = 20 }` would become `{ A = 1, B = -0.5, #x = 5, #y = 10 }`.

To be completely clear, this does not _solve_ for `A`. It rearranges the equation in such a way that it allows you to express `A` in terms of `B`.

### 2.3 Actually building it

```rs
occ := HashMap::new<u64, u64[]>();
count := Array::filled<u64>(eqs.len());
ready := []u64;

for i, row in eqs.iter().enumerate() {
    for k in day07::vars(row) {
        occ.get_or_insert(k, []u64).push(i);
        count[i] += 1;
    }
    if count[i] == 1 { ready.push(i); }
}
```

where `occ` describes which instructions reference this one.

Essentially:

- Get all variables in the row that aren't RHS
- Put these into `occ`
- If the number of variables in the equation is one, then add it to `ready`, since it is the trivial case.

---

## 3. Singleton propagation

```rs
while (_, i) := ready.pop() {
    if count[i] != 1 { continue; }

    v := day07::pivot(eqs[i], rows);
    count[i] = 0;

    for j in occ.get_unchecked(v) {
        if count[j] == 0 { continue; }
        day07::elim(eqs[j], eqs[i], v);
        count[j] -= 1;
        if count[j] == 1 { ready.push(j); }
    }
}
```

Essentially:

- Take an equation out of `ready`.
- If it still has exactly one unresolved variable, then you can trivially pivot on it.
- Mark the equation as solved by setting `count[i] = 0`
- Find every other instruction that references this one using `occ`
- Substitute this solved equation into those instructions via `elim`
- Decrease their unresolved variable counts
- Now, if a row has suddenly become trivial, then push it to `ready`, and do this until `ready` becomes empty.

---

All together:

```rs
fn day07::propagate<Row>(Row[] eqs, Row[] rows) {
    occ := HashMap::new<u64, u64[]>();
    count := Array::filled<u64>(eqs.len());
    ready := []u64;

    for i, row in eqs.iter().enumerate() {
        for k in day07::vars(row) {
            occ.get_or_insert(k, []u64).push(i);
            count[i] += 1;
        }
        if count[i] == 1 { ready.push(i); }
    }

    while (_, i) := ready.pop() {
        if count[i] != 1 { continue; }

        v := day07::pivot(eqs[i], rows);
        count[i] = 0;

        for j in occ.get_unchecked(v) {
            if count[j] == 0 { continue; }
            day07::elim(eqs[j], eqs[i], v);
            count[j] -= 1;
            if count[j] == 1 { ready.push(j); }
        }
    }

    return (0u64..eqs.len()).filter_with(fn: x1[it] >= 2, count);
}
```

This solves what it can, slotting into `rows`, and then picks all equations which still have at least 2 unknowns left to solve, and then returns those to be solved at the next step.

---

## 4. Forward gaussian elimination

The left over equations (i.e the ones which have 2 or more unknowns after the singleton propagation) are now passed through standard Gaussian elimination:

```rs
pivots := []u64;

for row in day07::propagate(eqs, rows).map_with(fn: x1[it], eqs) {
    for q in pivots { day07::elim(row, rows.get_unchecked(q), q); }
    pivots.push(day07::pivot(row, rows));
}
```

For each remaining equation:

1. Eliminate all previously selected `pivot` variables
2. Select a new `pivot` variable
3. Normalize its coefficient
4. Store it in `rows` and `pivots`

### 4.1 Elimination

My elimination function:

```rs
fn day07::elim<Row>(Row a, Row b, u64 p) {
    f := a.get(p).unwrap_or(0.0);
    if math::abs(f) <= 1e-6 { return; }
    for k in b.keys() { day07::add(a, k, -f * b.get_unchecked(k)); }
}
```

performs `R_a -= f * R_b`.

### 4.2 How does Gaussian elimination work?

Let's assume that you have:

- `A + B = (10, 20)`
- `A - B = (2, 4)`

These equations are not solvable on their own since both contain two unknown locations.

---

1. Remove variables which are already solved:

```rs
for q in pivots {
    day07::elim(row, rows.get_unchecked(q), q);
}
```

Some locations may already have been solved during propagation, or by earlier equations in this second stage.

This loop takes each known location and removes it from the current equation.

2. Pick one location to solve for:

```rs
pivots.push(day07::pivot(row, rows));
```

This picks a location from the equation and makes its coefficient equal to 1.

For example, if the equation is `2A + B = (10, 20)`, and we pick `A` as the pivot, the equation is divided by 2 into `A + 0.5B = (5, 10)`.

Now this tells us exactly how to relate `A` to `B`: `A = (5, 10) - 0.5B`.

The `pivot` function also saves this equation in `rows` for location `A` because by doing this other equations can use it later.

Repeating this for all remaining equations gives you a set of simplified equations, where each new pivot is cleared of all earlier pivots.

---

Note:

- I originally used Gauss-Jordan elimiation rather than standard gaussian elimination. Originally, I used Gauss-Jordan, but it ran quite slowly. In theory, that would be able to replace the entire propagation + gaussian elimination.
- I don't do a backward pass. Normally, after forward gaussian elimination, you'd use back-substitution to work out the remaining variables. However, for this input, `SHOVEL` and `X` are both solved during singleton propagation, so their rows contain only their own location variable and the RHS.

## 5. Reading out the answer

```rs
return #["SHOVEL", "X"].iter().map_with(fn: x1[day07::interner.intern(it)], rows)
    .cartesian_product(day07::xy).map(fn: #cast(u64, it.x[it.y])).collect();
```

The answer will be at `(shovel["#x"], shovel["#y"])` for part 1 and `(X["#x"], X["#y"])` for part 2. Since this algorithm does a more "complete" form of the part 1 algorithm, part 1 is also solved by this.

---

This solution runs in:

```sh
Day 7 ran in 7653.323557us (263 attempts)
Day 7: Day::Dynamic(&[11864, 12266, 12868, 12000])
```

on my machine.
