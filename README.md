# Neonwilds: Veilreach

A Minecraft Java 26.3 adventure dimension built with Fabric.

## Explore the Veilreach

The Veilreach is a pocket world with three regions, each with its own atmosphere, terrain palette, natural resources and hostile or passive inhabitants.

- **Ashen Fen** — dark wetlands with swamp vegetation, sugar cane, coal, iron and copper. Bats drift through the fog; witches and slimes make the waterline dangerous.
- **Glassroot Grove** — pale woodland with birch and forest growth, flowers, grass, and deposits of lapis and diamond. Foxes and rabbits roam beneath the canopy; rare allays and glow squids add an otherworldly feel.
- **Ember Barrens** — a scorched, dry region with dead bushes and fire patches. Magma cubes, blazes and skeletons patrol its mineral-rich ground.

The dimension uses a multi-noise biome source so the three regions are distributed through the world rather than being separate preset maps.

## Enter the dimension

Install the built JAR into a Fabric 26.3 instance, create or load a world, then use:

```mcfunction
/execute in neonwilds:veilreach run tp @s 0 100 0
```

Return to the Overworld:

```mcfunction
/execute in minecraft:overworld run tp @s 0 120 0
```

Use Creative mode for initial exploration. World generation is data-driven and uses vanilla configured features and entities; the project does not yet add custom blocks, items, mobs, portals or structures.

## Build

- Minecraft: 26.3
- Fabric Loader: 0.20.1
- Fabric API: 0.168.0+26.3
- Fabric Loom: 1.17.21
- Gradle wrapper target: 9.6.0
- Java: 25

Run `gradle build`. The JAR is written to `build/libs/`. GitHub Actions is configured to build the project on pushes and pull requests.

## Project layout

- `src/main/java` — Fabric mod entrypoint
- `src/main/resources/data/neonwilds/dimension` — Veilreach dimension
- `src/main/resources/data/neonwilds/worldgen` — custom biome definitions
- `.github/workflows/build.yml` — automated build
