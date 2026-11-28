// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate
  var grapeJuiceAmount = 27000
  var grapeJuices = [
    {
      fruit: 'vinery:red_grape',
      seed: 'vinery:red_grape_seeds',
      fluid: 'doaddonfluids:red_grapejuice',
      bottle: 'vinery:red_grapejuice',
      id: 'red_grapejuice_from_pressing_grapes'
    },
    {
      fruit: 'vinery:white_grape',
      seed: 'vinery:white_grape_seeds',
      fluid: 'doaddonfluids:white_grapejuice',
      bottle: 'vinery:white_grapejuice',
      id: 'white_grapejuice_from_pressing_grapes'
    },
    {
      fruit: 'vinery:jungle_grapes_red',
      seed: 'vinery:jungle_grape_seeds_red',
      fluid: 'doaddonfluids:jungle_red_grapejuice',
      bottle: 'vinery:red_jungle_grapejuice',
      id: 'red_jungle_grapejuice'
    },
    {
      fruit: 'vinery:jungle_grapes_white',
      seed: 'vinery:jungle_grape_seeds_white',
      fluid: 'doaddonfluids:jungle_white_grapejuice',
      bottle: 'vinery:white_jungle_grapejuice',
      id: 'white_jungle_grapejuice'
    },
    {
      fruit: 'vinery:savanna_grapes_red',
      seed: 'vinery:savanna_grape_seeds_red',
      fluid: 'doaddonfluids:savanna_red_grapejuice',
      bottle: 'vinery:red_savanna_grapejuice',
      id: 'red_savanna_grapejuice'
    },
    {
      fruit: 'vinery:savanna_grapes_white',
      seed: 'vinery:savanna_grape_seeds_white',
      fluid: 'doaddonfluids:savanna_white_grapejuice',
      bottle: 'vinery:white_savanna_grapejuice',
      id: 'white_savanna_grapejuice'
    },
    {
      fruit: 'vinery:taiga_grapes_red',
      seed: 'vinery:taiga_grape_seeds_red',
      fluid: 'doaddonfluids:taiga_red_grapejuice',
      bottle: 'vinery:red_taiga_grapejuice',
      id: 'red_taiga_grapejuice'
    },
    {
      fruit: 'vinery:taiga_grapes_white',
      seed: 'vinery:taiga_grape_seeds_white',
      fluid: 'doaddonfluids:taiga_white_grapejuice',
      bottle: 'vinery:white_taiga_grapejuice',
      id: 'white_taiga_grapejuice'
    }
  ]

  if (has('create') && has('vinery') && has('doaddonfluids')) {
    cmhCreate.pressing('vinery:apple_juice', [
      'minecraft:apple'
    ]).id('cmh:synergy/food/apple_juice_from_pressing_apple')

    cmhCreate.pressing('vinery:apple_mash', [
      'vinery:apple_juice'
    ]).id('cmh:synergy/food/apple_mash_from_pressing_juice')

    grapeJuices.forEach(juice => {
      cmhCreate.mixing([
        Fluid.of(juice.fluid, grapeJuiceAmount),
        juice.seed
      ], [
        juice.fruit
      ]).id('cmh:synergy/food/' + juice.id)

      cmhCreate.filling(juice.bottle, [
        'vinery:wine_bottle',
        Fluid.of(juice.fluid, grapeJuiceAmount)
      ]).id('cmh:synergy/food/' + juice.id + '_from_spout')

      cmhCreate.emptying([
        'vinery:wine_bottle',
        Fluid.of(juice.fluid, grapeJuiceAmount)
      ], juice.bottle).id('cmh:synergy/food/' + juice.id + '_from_draining_bottle')
    })
  }
})
