// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('chipped')) {
    event.shaped('chipped:carpenters_table', [
      'SAS',
      'PCP',
      'SAS'
    ], {
      S: 'create:shaft',
      A: 'create:andesite_alloy',
      P: '#minecraft:planks',
      C: 'minecraft:crafting_table'
    }).id('cmh:synergy/deco/chipped_carpenters_table')

    event.shaped('chipped:mason_table', [
      'SAS',
      'PCP',
      'SAS'
    ], {
      S: 'create:shaft',
      A: 'create:andesite_alloy',
      P: 'minecraft:stone',
      C: 'minecraft:stonecutter'
    }).id('cmh:synergy/deco/chipped_mason_table')

    event.shaped('chipped:glassblower', [
      ' A ',
      'GFG',
      'SPS'
    ], {
      A: 'create:andesite_alloy',
      G: 'minecraft:glass',
      F: 'create:encased_fan',
      S: 'create:shaft',
      P: '#minecraft:planks'
    }).id('cmh:synergy/deco/chipped_glassblower')

    event.shaped('chipped:tinkering_table', [
      'AEA',
      'RCR',
      'SPS'
    ], {
      A: 'create:andesite_alloy',
      E: 'create:electron_tube',
      R: 'minecraft:redstone',
      C: 'minecraft:crafting_table',
      S: 'create:shaft',
      P: '#minecraft:planks'
    }).id('cmh:synergy/deco/chipped_tinkering_table')
  }
})
