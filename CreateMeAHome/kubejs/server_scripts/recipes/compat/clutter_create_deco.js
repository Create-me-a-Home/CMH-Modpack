// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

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
      cmhCreate.deploying(`clutter:${wood}_chair`, [
        `minecraft:${wood}_stairs`,
        'minecraft:stick'
      ]).id(`cmh:synergy/furniture/clutter/${wood}_chair_from_deploying`)

      cmhCreate.deploying(`clutter:${wood}_table`, [
        `minecraft:${wood}_slab`,
        'minecraft:stick'
      ]).id(`cmh:synergy/furniture/clutter/${wood}_table_from_deploying`)

      cmhCreate.deploying(`clutter:${wood}_bench`, [
        `minecraft:${wood}_stairs`,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/furniture/clutter/${wood}_bench_from_deploying`)

      cmhCreate.cutting(`clutter:${wood}_short_bench`, [
        `clutter:${wood}_bench`
      ]).id(`cmh:synergy/furniture/clutter/${wood}_short_bench_from_sawing_bench`)

      cmhCreate.deploying(`clutter:${wood}_shelf`, [
        `minecraft:${wood}_slab`,
        'minecraft:stick'
      ]).id(`cmh:synergy/furniture/clutter/${wood}_shelf_from_deploying`)
    })

    var strippedFurnitureWoods = clutterWoods.filter(wood => wood !== 'bamboo')

    strippedFurnitureWoods.forEach(wood => {
      var strippedLog = wood === 'crimson' || wood === 'warped'
        ? `minecraft:stripped_${wood}_stem`
        : `minecraft:stripped_${wood}_log`

      cmhCreate.cutting(`clutter:stripped_${wood}_chair`, [
        `clutter:${wood}_chair`
      ]).id(`cmh:synergy/furniture/clutter/stripped_${wood}_chair_from_sawing_chair`)

      cmhCreate.cutting(`clutter:stripped_${wood}_table`, [
        `clutter:${wood}_table`
      ]).id(`cmh:synergy/furniture/clutter/stripped_${wood}_table_from_sawing_table`)

      cmhCreate.deploying(`clutter:stripped_${wood}_bench`, [
        strippedLog,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/furniture/clutter/stripped_${wood}_bench_from_deploying`)
    })

    cmhCreate.deploying('clutter:redwood_chair', [
      'clutter:redwood_planks',
      'minecraft:stick'
    ]).id('cmh:synergy/furniture/clutter/redwood_chair_from_deploying')

    cmhCreate.deploying('clutter:redwood_table', [
      'clutter:redwood_planks',
      'minecraft:stick'
    ]).id('cmh:synergy/furniture/clutter/redwood_table_from_deploying')

    cmhCreate.deploying('clutter:redwood_bench', [
      'clutter:redwood_planks',
      'clutter:redwood_planks'
    ]).id('cmh:synergy/furniture/clutter/redwood_bench_from_deploying')

    cmhCreate.cutting('clutter:redwood_short_bench', [
      'clutter:redwood_bench'
    ]).id('cmh:synergy/furniture/clutter/redwood_short_bench_from_sawing_bench')

    cmhCreate.deploying('clutter:redwood_shelf', [
      'clutter:redwood_planks',
      'minecraft:stick'
    ]).id('cmh:synergy/furniture/clutter/redwood_shelf_from_deploying')
  }
})
