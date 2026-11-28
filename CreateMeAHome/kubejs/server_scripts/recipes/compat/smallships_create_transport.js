// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('smallships')) {
    event.remove({ output: 'smallships:sail' })
    event.remove({ output: 'smallships:cannon_ball' })

    cmhCreate.compacting('smallships:sail', [
      '#minecraft:wool',
      '#minecraft:wool',
      '#minecraft:wool',
      '#minecraft:logs',
      'minecraft:lead',
      'minecraft:lead'
    ]).id('cmh:synergy/transport/smallships_sail_from_compacting')

    cmhCreate.compacting('4x smallships:cannon_ball', [
      '4x minecraft:iron_nugget',
      'minecraft:gunpowder'
    ]).id('cmh:synergy/transport/smallships_cannon_balls_from_compacting')
  }
})
