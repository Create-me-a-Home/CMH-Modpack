// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('handcrafted')) {
    var furnitureWoods = [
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

    furnitureWoods.forEach(wood => {
      cmhCreate.deploying(`handcrafted:${wood}_chair`, [
        `minecraft:${wood}_stairs`,
        'minecraft:stick'
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_chair_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_table`, [
        `minecraft:${wood}_slab`,
        'create:shaft'
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_table_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_bench`, [
        `minecraft:${wood}_stairs`,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_bench_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_dining_bench`, [
        `handcrafted:${wood}_bench`,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_dining_bench_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_shelf`, [
        `minecraft:${wood}_slab`,
        'minecraft:stick'
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_shelf_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_drawer`, [
        `minecraft:${wood}_planks`,
        'minecraft:chest'
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_drawer_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_cupboard`, [
        `handcrafted:${wood}_drawer`,
        `minecraft:${wood}_trapdoor`
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_cupboard_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_counter`, [
        `minecraft:${wood}_planks`,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_counter_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_nightstand`, [
        `handcrafted:${wood}_drawer`,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_nightstand_from_deploying`)

      cmhCreate.deploying(`handcrafted:${wood}_side_table`, [
        `handcrafted:${wood}_table`,
        `minecraft:${wood}_slab`
      ]).id(`cmh:synergy/deco/handcrafted/${wood}_side_table_from_deploying`)
    })

    cmhCreate.deploying('handcrafted:bench', [
      '#minecraft:planks',
      'create:shaft'
    ]).id('cmh:synergy/deco/handcrafted/generic_bench_from_deploying')

    cmhCreate.compacting('handcrafted:terracotta_medium_pot', [
      'minecraft:terracotta',
      'minecraft:clay_ball'
    ]).id('cmh:synergy/deco/handcrafted/terracotta_medium_pot_from_compacting')
  }
})
