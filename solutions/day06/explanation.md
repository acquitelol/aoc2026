# Setup

- Today was hard. Let me try and explain my reasoning for why my solution works. The main idea here is mostly just smart BFS applications.

I represent the lighting system as an undirected graph, where:

- each light is a node
- each wire is an edge
- each node stores its neighbors

That's done like this:

```rs
graph := DefaultMap::new<u64>(fn: HashSet::new<u64>());

for node, neighbors in lines.map(fn: it.split("-")) {
    node := u64::parse(node);

    for neighbor in neighbors.split(",").iter().map(u64::parse) {
        graph[node].add(neighbor);
        graph[neighbor].add(node);
    }
}
```

I also then have a BFS function which is used throughout the code for both parts.

# Part 1

1. Find the corners in the grid.

Every light in the grid has a certain number of neighbors depending on its placement within it.

- Corner: 2 neighbors
- Edge: 3 neighbors
- Interior: 4 neighbors

Therefore, a node with exactly 2 neighbors _must_ be a corner.

2. After finding all of the corners in the grid, run BFS on each corner to get the array of distances. This is not necessarily the shortest path, but rather the shortest _paths_ to each other node.

This gives you _four distance arrays_, one for each corner. Something notable here is that the middle of a square grid is equidistant from all four corners.

That means that, for a grid such as this one with a side length `N`:

- The middle is at `(k, k)`
- Each corner is at a manhattan distance `2k` from the center
- Note: `k = (N - 1) / 2`

This means that you can find the middle without knowing the actual grid coords!

Now, for something relatively smart (I know):

Since the grid just so happens to be a square:

- `N = sqrt(number of lights)`
- The distance from any corner to the center is defined by `D = N - 1`

Then:

```rs
dists.iter().all_with(
    fn: it[x1.x] == x1.y,
    (start, D)
)
```

In other words: `forall c in corners, dist(c, start) = N - 1`, so if this is true, then you are at the center.

# Part 2

Alright, so this one actually just so happened to be correct for my input, and there is a mistake that I will address, but the bulk of my solution is still valid so I will explain it.

Basically, you are told the coordinates of 3 lights:

- `1` => `(47, 30)`
- `2` => `(29, 59)`
- `3` => `(56, 35)`

And are tasked to find out the coordinates of light 2026.

The most important thing to note, and the main thing used to solve the problem, is the fact that this is a grid where the BFS distance is the same as the Manhattan distance.

For two points: `d((x1, y1), (x2, y2)) = |x1 - x2| + |y1 - y2|`.

You can use this to work backwards and find the answer for the 2026th light.

The way I implemented this is as follows:

```rs
(p1, p2, p3) := ((47, 30), (29, 59), (56, 35));
(a, b, c) := (1..=3).map_with(fn: day06::bfs(x1, it)[2026], graph).collect();
```

Now, you know the distance from each light id `(1..=3)` to `2026`, but not the coordinates.

This gives you 3 equations to solve, with 2 unknowns, `x` and `y`:

- `|x - 47| + |y - 30| = a`
- `|x - 29| + |y - 59| = b`
- `|x - 56| + |y - 35| = c`

The problem space is so small here that you can brute force.

```rs
res := (0u64, 0u64);

for ((done, x) := (false, 0); !done && x < 60 ; x += 1) {
    for y := 0; y < 60; y += 1 {
        if [p1, p2, p3].iter().zip([a, b, c])
            .all_with(fn: x1.manhattan(it.x) == it.y, (x, y))
        {
            res = (x + 1, y + 1);
            done = true;
        }
    }
}
```

You can simply try every point within a `60x60` grid and check whether the manhattan distance is equal to the BFS distance for all 3 points/lights. If so, then you've found your coordinates. You're done!

Now, you're not quite done. I originally got a wrong answer doing this, and assumed it could be an off-by-one error and so added `1` to both `x` and `y`, and this happened to work for my input, but does not work for any arbitrary input.

This is because, geometrically, the solution lies within `(29, 49)` and `(39, 59)`, all points which contain the same manhattan distance as the solution. This is because 3 manhattan distance points do not necessarily determine a point uniquely.

[how do you find the coordinates uniquely rather than within a range]
