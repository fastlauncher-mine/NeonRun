# Neonwilds: Veilreach

A Minecraft Java 26.3 adventure dimension built with Fabric.

## Explore the Veilreach

The Veilreach combines the original regions with three additional biomes:

- **Ashen Fen** — foggy wetlands.
- **Glassroot Grove** — a calmer, pale woodland.
- **Ember Barrens** — scorched terrain.
- **Whispering Woods** — a darker forest with hanging vines and Veilwillow trees.
- **Sunlit Glade** — a bright, gentle region with Glassbloom trees.
- **Hollow Mines** — a shadowy underground-themed region with bats and hostile cave creatures.

The Veilwillow and Glassbloom are custom world-generation tree features, but currently reuse vanilla mangrove and cherry logs/leaves. They do not add new block IDs or custom textures.

## Structures

The Hollow Mines biome has a custom mineshaft structure entry and a dense structure placement. The biome tags also allow vanilla abandoned camps, plains villages, ruined portals and swamp huts to generate in selected Veilreach biomes.

These are data-pack world-generation definitions. Actual in-game generation still needs to be checked in a Minecraft 26.3 client.

## Enter the dimension

Install the built JAR into a Fabric 26.3 instance, create or load a world, then use:

```mcfunction
/execute in neonwilds:veilreach run tp @s 0 100 0
```

Return to the Overworld:

```mcfunction
/execute in minecraft:overworld run tp @s 0 120 0
```

Use Creative mode for initial exploration.

## Build

- Minecraft: 26.3
- Fabric Loader: 0.20.1
- Fabric API: 0.168.0+26.3
- Fabric Loom: 1.17.21
- Java: 25

Run `gradle build`. The JAR is written to `build/libs/`. GitHub Actions validates JSON syntax and builds the project on pushes and pull requests.

## Project layout

- `src/main/java` — Fabric mod entrypoint
- `src/main/resources/data/neonwilds/dimension` — Veilreach dimension
- `src/main/resources/data/neonwilds/worldgen` — biome, feature and structure definitions
- `src/main/resources/data/minecraft/tags/worldgen/biome/has_structure` — vanilla structure biome tags
- `.github/workflows/build.yml` — automated build
