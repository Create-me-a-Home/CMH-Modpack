// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('betterarcheology')) {
    event.remove({ output: 'betterarcheology:iron_brush' })
    event.remove({ output: 'betterarcheology:diamond_brush' })
    event.remove({ output: 'betterarcheology:unidentified_artifact' })

    event.shaped('betterarcheology:iron_brush', [
      'F',
      'I',
      'S'
    ], {
      F: 'minecraft:feather',
      I: 'create:iron_sheet',
      S: 'minecraft:stick'
    }).id('cmh:synergy/progression/iron_brush_from_iron_sheet')

    event.shaped('betterarcheology:diamond_brush', [
      'F',
      'D',
      'S'
    ], {
      F: 'minecraft:feather',
      D: 'minecraft:diamond',
      S: 'create:shaft'
    }).id('cmh:synergy/progression/diamond_brush_from_shaft')

    cmhCreate.compacting('betterarcheology:unidentified_artifact', [
      '9x betterarcheology:artifact_shards'
    ]).id('cmh:synergy/progression/unidentified_artifact_from_compacting_shards')
  }
})
