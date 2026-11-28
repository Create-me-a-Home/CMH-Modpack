// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('create_ironworks')) {
    event.remove({ output: 'create_ironworks:steel_ingot', type: 'minecraft:crafting_shaped' })
    event.remove({ output: 'create_ironworks:steel_ingot', type: 'minecraft:crafting_shapeless' })
    event.remove({ output: 'create_ironworks:steel_block', type: 'minecraft:crafting_shaped' })
    event.remove({ output: 'create_ironworks:steel_nugget', type: 'minecraft:crafting_shapeless' })

    createRecipe('milling', 'create_ironworks:coal_dust', [
      'minecraft:coal'
    ], 'cmh:synergy/metals/coal_dust_from_milling')

    createRecipe('milling', 'create_ironworks:charcoal_dust', [
      'minecraft:charcoal'
    ], 'cmh:synergy/metals/charcoal_dust_from_milling')

    createRecipe('mixing', '2x create_ironworks:steel_ingot', [
      'minecraft:iron_ingot',
      'minecraft:iron_ingot',
      'create_ironworks:coal_dust',
      'create_ironworks:coal_dust',
      'create_ironworks:coal_dust',
      'create_ironworks:coal_dust'
    ], 'cmh:synergy/metals/steel_from_superheated_mixing', { heatRequirement: 'superheated' })

    createRecipe('mixing', '2x create_ironworks:steel_ingot', [
      'minecraft:iron_ingot',
      'minecraft:iron_ingot',
      'create_ironworks:charcoal_dust',
      'create_ironworks:charcoal_dust',
      'create_ironworks:charcoal_dust',
      'create_ironworks:charcoal_dust'
    ], 'cmh:synergy/metals/steel_from_superheated_charcoal_mixing', { heatRequirement: 'superheated' })

    createRecipe('compacting', 'create_ironworks:steel_block', [
      '9x create_ironworks:steel_ingot'
    ], 'cmh:synergy/metals/steel_block_from_compacting')

    createRecipe('compacting', 'create_ironworks:bronze_block', [
      '9x create_ironworks:bronze_ingot'
    ], 'cmh:synergy/metals/bronze_block_from_compacting')

    createRecipe('compacting', 'create_ironworks:tin_block', [
      '9x create_ironworks:tin_ingot'
    ], 'cmh:synergy/metals/tin_block_from_compacting')

    createRecipe('mixing', '2x create_ironworks:bronze_ingot', [
      'minecraft:copper_ingot',
      'minecraft:copper_ingot',
      'create_ironworks:tin_ingot'
    ], 'cmh:synergy/metals/bronze_from_heated_mixing', { heatRequirement: 'heated' })

    event.shapeless('9x create_ironworks:steel_ingot', [
      'create_ironworks:steel_block'
    ]).id('cmh:synergy/metals/steel_ingots_from_block')

    event.shapeless('9x create_ironworks:steel_nugget', [
      'create_ironworks:steel_ingot'
    ]).id('cmh:synergy/metals/steel_nuggets_from_ingot')

    event.shapeless('create_ironworks:steel_ingot', [
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget',
      'create_ironworks:steel_nugget'
    ]).id('cmh:synergy/metals/steel_ingot_from_nuggets')

    event.shapeless('9x create_ironworks:bronze_ingot', [
      'create_ironworks:bronze_block'
    ]).id('cmh:synergy/metals/bronze_ingots_from_block')

    event.shapeless('9x create_ironworks:tin_ingot', [
      'create_ironworks:tin_block'
    ]).id('cmh:synergy/metals/tin_ingots_from_block')
  }
})
