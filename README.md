# Neonwilds

A Minecraft Java 26.3 + Fabric adventure mod. The old NeonRun iOS project has been replaced.

## The idea

Explore the **Veilreach**, a strange pocket dimension with three custom biomes:

- **Ashen Fen** — silver reeds, black water, drifting embers and a muted, foggy atmosphere.
- **Glassroot Grove** — pale crystal-root trees, luminous undergrowth and a cool blue-green haze.
- **Ember Barrens** — scorched soil, glowing cracks and heat-shimmer colours.

This first foundation adds the dimension and biome data. It is intentionally a small, clean starting point; custom blocks, mobs, structures, sounds and portal progression can be layered on next.

## Build

- Minecraft: 26.3
- Loader: Fabric
- Java: 25
- Gradle: 9.6
- Fabric Loom: 1.17

Run `gradle build` (or use the included GitHub Actions workflow). The mod JAR is created in `build/libs/`.

## Try the dimension

After installing the built JAR in a Fabric 26.3 instance, create/load a world and run:

```mcfunction
/execute in neonwilds:veilreach run tp @s 0 100 0
```

Return to the Overworld:

```mcfunction
/execute in minecraft:overworld run tp @s 0 120 0
```

The biome data is part of the dimension's multi-noise biome source; travel around to find all three regions.

## Dependencies

Fabric Loader is required. Fabric API is included as a mod dependency for future gameplay features.
