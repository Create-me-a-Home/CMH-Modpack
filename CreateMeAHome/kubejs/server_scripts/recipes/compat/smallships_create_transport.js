// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('smallships')) {
    // Small Ships 2.x has no smallships:sail item any more (the sail upgrade is cotton_sails), so its old compacting recipe is gone.
    event.remove({ output: 'smallships:cannon_ball' })

    cmhCreate.compacting('4x smallships:cannon_ball', [
      '4x minecraft:iron_nugget',
      'minecraft:gunpowder'
    ]).id('cmh:synergy/transport/smallships_cannon_balls_from_compacting')
  }
})
