// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('dustydecorations')) {
    var dustyWoods = [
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

    dustyWoods.forEach(wood => {
      cmhCreate.deploying(`dustydecorations:${wood}_chair`, [
        `minecraft:${wood}_stairs`,
        'minecraft:stick'
      ]).id(`cmh:synergy/furniture/dusty/${wood}_chair_from_deploying`)

      cmhCreate.deploying(`dustydecorations:${wood}_shelf`, [
        `minecraft:${wood}_slab`,
        'minecraft:stick'
      ]).id(`cmh:synergy/furniture/dusty/${wood}_shelf_from_deploying`)
    })

    var awningColors = [
      'black',
      'blue',
      'brown',
      'cyan',
      'gray',
      'green',
      'light_blue',
      'light_gray',
      'lime',
      'magenta',
      'orange',
      'pink',
      'purple',
      'red',
      'white',
      'yellow'
    ]

    awningColors.forEach(color => {
      cmhCreate.deploying(`dustydecorations:${color}_wool_awning`, [
        `minecraft:${color}_carpet`,
        'minecraft:stick'
      ]).id(`cmh:synergy/furniture/dusty/${color}_wool_awning_from_deploying`)
    })
  }
})
