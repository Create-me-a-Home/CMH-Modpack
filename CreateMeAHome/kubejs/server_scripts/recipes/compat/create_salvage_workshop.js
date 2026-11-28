// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('handcrafted')) {
    var handcraftedWoods = [
      'oak',
      'spruce',
      'birch',
      'jungle',
      'acacia',
      'dark_oak',
      'mangrove',
      'cherry',
      'bamboo',
      'crimson',
      'warped'
    ]

    handcraftedWoods.forEach(wood => {
      cmhCreate.cutting([
        `minecraft:${wood}_planks`,
        '2x minecraft:stick'
      ], [
        `handcrafted:${wood}_chair`
      ]).id(`cmh:synergy/salvage/handcrafted/${wood}_chair_from_sawing`)

      cmhCreate.cutting([
        `minecraft:${wood}_planks`,
        `minecraft:${wood}_slab`
      ], [
        `handcrafted:${wood}_table`
      ]).id(`cmh:synergy/salvage/handcrafted/${wood}_table_from_sawing`)

      cmhCreate.cutting([
        `minecraft:${wood}_stairs`,
        `minecraft:${wood}_slab`
      ], [
        `handcrafted:${wood}_bench`
      ]).id(`cmh:synergy/salvage/handcrafted/${wood}_bench_from_sawing`)

      cmhCreate.cutting([
        `minecraft:${wood}_planks`,
        'minecraft:chest'
      ], [
        `handcrafted:${wood}_drawer`
      ]).id(`cmh:synergy/salvage/handcrafted/${wood}_drawer_from_sawing`)

      cmhCreate.cutting([
        `minecraft:${wood}_planks`,
        `minecraft:${wood}_trapdoor`
      ], [
        `handcrafted:${wood}_cupboard`
      ]).id(`cmh:synergy/salvage/handcrafted/${wood}_cupboard_from_sawing`)
    })
  }

  if (has('create') && has('clutter')) {
    var clutterWoods = [
      'oak',
      'spruce',
      'birch',
      'jungle',
      'acacia',
      'dark_oak',
      'mangrove',
      'cherry',
      'bamboo',
      'crimson',
      'warped'
    ]

    clutterWoods.forEach(wood => {
      cmhCreate.cutting([
        `minecraft:${wood}_planks`,
        'minecraft:stick'
      ], [
        `clutter:${wood}_chair`
      ]).id(`cmh:synergy/salvage/clutter/${wood}_chair_from_sawing`)

      cmhCreate.cutting([
        `minecraft:${wood}_planks`,
        'minecraft:stick'
      ], [
        `clutter:${wood}_table`
      ]).id(`cmh:synergy/salvage/clutter/${wood}_table_from_sawing`)

      cmhCreate.cutting([
        `minecraft:${wood}_stairs`,
        `minecraft:${wood}_slab`
      ], [
        `clutter:${wood}_bench`
      ]).id(`cmh:synergy/salvage/clutter/${wood}_bench_from_sawing`)

      cmhCreate.cutting([
        `minecraft:${wood}_slab`,
        'minecraft:stick'
      ], [
        `clutter:${wood}_shelf`
      ]).id(`cmh:synergy/salvage/clutter/${wood}_shelf_from_sawing`)
    })

    cmhCreate.cutting([
      'clutter:redwood_planks',
      'minecraft:stick'
    ], [
      'clutter:redwood_chair'
    ]).id('cmh:synergy/salvage/clutter/redwood_chair_from_sawing')

    cmhCreate.cutting([
      'clutter:redwood_planks',
      'minecraft:stick'
    ], [
      'clutter:redwood_table'
    ]).id('cmh:synergy/salvage/clutter/redwood_table_from_sawing')

    cmhCreate.cutting([
      '2x clutter:redwood_planks'
    ], [
      'clutter:redwood_bench'
    ]).id('cmh:synergy/salvage/clutter/redwood_bench_from_sawing')
  }

  if (has('create') && has('shutter')) {
    var shutterWoods = [
      'oak',
      'spruce',
      'birch',
      'jungle',
      'acacia',
      'dark_oak',
      'mangrove',
      'cherry',
      'bamboo',
      'crimson',
      'warped'
    ]

    shutterWoods.forEach(wood => {
      cmhCreate.cutting(`minecraft:${wood}_trapdoor`, [
        `shutter:${wood}_shutter`
      ]).id(`cmh:synergy/salvage/shutter/${wood}_trapdoor_from_sawing_shutter`)
    })
  }

  if (has('create') && has('beautify')) {
    var blindWoods = [
      'oak',
      'spruce',
      'birch',
      'jungle',
      'acacia',
      'dark_oak',
      'mangrove',
      'cherry',
      'bamboo',
      'crimson',
      'warped'
    ]

    blindWoods.forEach(wood => {
      cmhCreate.cutting(`minecraft:${wood}_trapdoor`, [
        `beautify:${wood}_blinds`
      ]).id(`cmh:synergy/salvage/beautify/${wood}_trapdoor_from_sawing_blinds`)

      cmhCreate.cutting([
        `minecraft:${wood}_planks`,
        'minecraft:stick'
      ], [
        `beautify:${wood}_picture_frame`
      ]).id(`cmh:synergy/salvage/beautify/${wood}_picture_frame_from_sawing`)
    })

    cmhCreate.cutting([
      'minecraft:quartz',
      'minecraft:stick'
    ], [
      'beautify:quartz_picture_frame'
    ]).id('cmh:synergy/salvage/beautify/quartz_picture_frame_from_sawing')
  }

  if (has('create') && has('createdeco')) {
    cmhCreate.milling([
      'minecraft:iron_nugget',
      'minecraft:iron_nugget'
    ], [
      'createdeco:iron_window_pane'
    ]).id('cmh:synergy/salvage/createdeco/iron_nuggets_from_milling_window_pane')

    cmhCreate.milling([
      'minecraft:copper_ingot'
    ], [
      'createdeco:copper_window_pane'
    ]).id('cmh:synergy/salvage/createdeco/copper_ingot_from_milling_window_pane')
  }
})
