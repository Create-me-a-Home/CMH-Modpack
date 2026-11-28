// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('immersive_aircraft')) {
    event.remove({ output: 'immersive_aircraft:propeller' })
    event.remove({ output: 'immersive_aircraft:engine' })

    event.shaped('immersive_aircraft:propeller', [
      ' A ',
      'ASA',
      ' A '
    ], {
      A: 'create:andesite_alloy',
      S: 'create:shaft'
    }).id('cmh:synergy/aircraft/propeller_from_create_parts')

    event.shaped('immersive_aircraft:engine', [
      'IPI',
      'ACA',
      'IFI'
    ], {
      I: 'minecraft:iron_ingot',
      P: 'create:precision_mechanism',
      A: 'create:andesite_alloy',
      C: 'minecraft:copper_block',
      F: 'minecraft:furnace'
    }).id('cmh:synergy/aircraft/engine_from_precision_mechanism')
  }
})
