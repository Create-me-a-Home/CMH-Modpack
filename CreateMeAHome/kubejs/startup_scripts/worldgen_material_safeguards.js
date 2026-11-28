// priority: 90
//
// Disabled on 2026-09-11: KubeJS 2001.6.5 for MC 1.20.1 does not support
// WorldgenEvents.add(). Leaving this enabled aborts server startup.
//
// WorldgenEvents.add(event => {
/*
  const { anchors } = event
  const overworldBiomes = [
    { category: 'beach' },
    { category: 'desert' },
    { category: 'extreme_hills' },
    { category: 'forest' },
    { category: 'icy' },
    { category: 'jungle' },
    { category: 'mesa' },
    { category: 'mushroom' },
    { category: 'ocean' },
    { category: 'plains' },
    { category: 'river' },
    { category: 'savanna' },
    { category: 'swamp' },
    { category: 'taiga' }
  ]

  const addOverworldReserve = (id, block, size, count, minY, maxY, noSurface) => {
    event.addOre(ore => {
      ore.id = id
      ore.block = block
      ore.biomes = overworldBiomes
      ore.spawnsIn = {
        blacklist: false,
        values: ['#minecraft:base_stone_overworld']
      }
      ore.size = size
      ore.count = count
      ore.squared = true
      ore.noSurface = noSurface
      ore.worldgenLayer = 'underground_ores'
      ore.height = anchors.triangleHeight(
        anchors.absolute(minY),
        anchors.absolute(maxY)
      )
    })
  }

  addOverworldReserve('cmh:material_safeguards/andesite_reserve', 'minecraft:andesite', 24, 6, -16, 96, 0.65)
  addOverworldReserve('cmh:material_safeguards/coal_reserve', 'minecraft:coal_ore', 13, 8, 0, 128, 0.5)
  addOverworldReserve('cmh:material_safeguards/iron_reserve', 'minecraft:iron_ore', 8, 6, -24, 72, 0.55)
  addOverworldReserve('cmh:material_safeguards/copper_reserve', 'minecraft:copper_ore', 10, 5, -16, 96, 0.55)
  addOverworldReserve('cmh:material_safeguards/redstone_reserve', 'minecraft:redstone_ore', 7, 4, -64, 24, 0.7)

  if (Platform.isLoaded('create')) {
    addOverworldReserve('cmh:material_safeguards/create_zinc_reserve', 'create:zinc_ore', 8, 4, -32, 72, 0.6)
  }

  if (Platform.isLoaded('create_ironworks')) {
    addOverworldReserve('cmh:material_safeguards/ironworks_tin_reserve', 'create_ironworks:tin_ore', 8, 4, -32, 72, 0.6)
  }
})
*/
