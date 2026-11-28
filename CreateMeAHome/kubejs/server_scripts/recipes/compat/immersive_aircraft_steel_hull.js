// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('immersive_aircraft') && has('create_ironworks')) {
    event.remove({ output: 'immersive_aircraft:hull' })

    event.shaped('immersive_aircraft:hull', [
      'SWS',
      'W W',
      'SWS'
    ], {
      S: 'create_ironworks:steel_ingot',
      W: '#minecraft:planks'
    }).id('cmh:synergy/aircraft/hull_from_steel_frame')
  }
})
