// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('clutter')) {
    var curtainColors = [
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

    curtainColors.forEach(color => {
      cmhCreate.deploying(`clutter:${color}_kitchen_curtains`, [
        `minecraft:${color}_carpet`,
        'minecraft:stick'
      ]).id(`cmh:synergy/furniture/clutter/${color}_kitchen_curtains_from_deploying`)

      cmhCreate.deploying(`clutter:long_${color}_kitchen_curtains`, [
        `clutter:${color}_kitchen_curtains`,
        `minecraft:${color}_carpet`
      ]).id(`cmh:synergy/furniture/clutter/long_${color}_kitchen_curtains_from_deploying`)

      cmhCreate.deploying(`clutter:tall_${color}_curtains`, [
        `clutter:${color}_kitchen_curtains`,
        `minecraft:${color}_wool`
      ]).id(`cmh:synergy/furniture/clutter/tall_${color}_curtains_from_deploying`)
    })
  }
})
