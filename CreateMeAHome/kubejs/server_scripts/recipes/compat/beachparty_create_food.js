// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('beachparty')) {
    cmhCreate.cutting('beachparty:coconut_open', [
      'beachparty:coconut'
    ]).id('cmh:synergy/food/open_coconut_from_sawing')
  }
})
