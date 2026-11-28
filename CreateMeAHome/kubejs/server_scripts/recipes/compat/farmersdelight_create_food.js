// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('farmersdelight')) {
    var cmhFoodMixing = (output, ingredients, heated) => {
      createRecipe(
        'mixing',
        output,
        ingredients,
        `cmh:delightful_creators_replacement/mixing/${output.split(':')[1]}`,
        heated ? { heatRequirement: 'heated' } : null
      )
    }

    var cmhFoodCutting = (output, input, id) => {
      createRecipe('cutting', output, [input], `cmh:delightful_creators_replacement/cutting/${id}`)
    }

    var cmhFoodPressing = (output, input, id) => {
      createRecipe('pressing', output, [input], `cmh:delightful_creators_replacement/pressing/${id}`)
    }

    createRecipe('cutting', '2x minecraft:bowl', [
      '#minecraft:planks'
    ], 'cmh:synergy/food/bowls_from_sawing_planks')

    createRecipe('cutting', 'farmersdelight:cutting_board', [
      '#minecraft:planks'
    ], 'cmh:synergy/food/cutting_board_from_sawing_planks', { processingTime: 100 })

    createRecipe('mixing', 'farmersdelight:cabbage_rolls', [
      'farmersdelight:cabbage_leaf',
      'farmersdelight:cabbage_leaf',
      'farmersdelight:cooked_rice',
      'minecraft:bowl'
    ], 'cmh:synergy/food/cabbage_rolls_from_mixing', { heatRequirement: 'heated' })

    createRecipe('mixing', 'farmersdelight:vegetable_soup', [
      'farmersdelight:cabbage_leaf',
      'farmersdelight:onion',
      'minecraft:carrot',
      'minecraft:potato',
      'minecraft:bowl'
    ], 'cmh:synergy/food/vegetable_soup_from_mixing', { heatRequirement: 'heated' })

    createRecipe('cutting', '2x farmersdelight:cabbage_leaf', [
      'farmersdelight:cabbage'
    ], 'cmh:synergy/food/cabbage_leaves_from_sawing_cabbage')

    createRecipe('pressing', 'farmersdelight:tomato_sauce', [
      'farmersdelight:tomato'
    ], 'cmh:synergy/food/tomato_sauce_from_pressing_tomato')

    createRecipe('mixing', 'farmersdelight:wheat_dough', [
      'minecraft:wheat',
      'minecraft:wheat',
      Fluid.of('minecraft:water', 250)
    ], 'cmh:synergy/food/wheat_dough_from_mixing_wheat')

    createRecipe('mixing', 'farmersdelight:raw_pasta', [
      'farmersdelight:wheat_dough',
      'minecraft:egg'
    ], 'cmh:synergy/food/raw_pasta_from_mixing_dough_and_egg')

    cmhFoodPressing('farmersdelight:apple_cider', 'minecraft:apple', 'apple_cider_from_pressing_apple')
    cmhFoodPressing('farmersdelight:melon_juice', 'minecraft:melon_slice', 'melon_juice_from_pressing_melon')
    cmhFoodPressing('farmersdelight:tomato_sauce', 'farmersdelight:tomato', 'tomato_sauce_from_pressing_tomato')

    cmhFoodMixing('farmersdelight:hot_cocoa', [
      'minecraft:cocoa_beans',
      'minecraft:sugar',
      'farmersdelight:milk_bottle'
    ], true)

    cmhFoodMixing('minecraft:mushroom_stew', [
      'minecraft:brown_mushroom',
      'minecraft:red_mushroom',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('minecraft:beetroot_soup', [
      '6x minecraft:beetroot',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('minecraft:rabbit_stew', [
      'minecraft:cooked_rabbit',
      'minecraft:baked_potato',
      'minecraft:carrot',
      'minecraft:brown_mushroom',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:pumpkin_soup', [
      'minecraft:pumpkin',
      'farmersdelight:onion',
      'farmersdelight:milk_bottle',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:chicken_soup', [
      'minecraft:cooked_chicken',
      'minecraft:carrot',
      'farmersdelight:cabbage_leaf',
      'farmersdelight:onion',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:vegetable_soup', [
      'farmersdelight:cabbage_leaf',
      'farmersdelight:onion',
      'minecraft:carrot',
      'minecraft:potato',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:baked_cod_stew', [
      'minecraft:cooked_cod',
      'minecraft:potato',
      'farmersdelight:tomato_sauce',
      'farmersdelight:onion',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:noodle_soup', [
      'farmersdelight:raw_pasta',
      'farmersdelight:cabbage_leaf',
      'minecraft:dried_kelp',
      'minecraft:bowl',
      Fluid.of('minecraft:water', 250)
    ], true)

    cmhFoodMixing('farmersdelight:beef_stew', [
      'minecraft:cooked_beef',
      'minecraft:carrot',
      'minecraft:potato',
      'farmersdelight:onion',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:fried_rice', [
      'farmersdelight:cooked_rice',
      'minecraft:egg',
      'minecraft:carrot',
      'farmersdelight:onion',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:mushroom_rice', [
      'farmersdelight:cooked_rice',
      'minecraft:brown_mushroom',
      'minecraft:red_mushroom',
      'farmersdelight:onion',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:pasta_with_meatballs', [
      'farmersdelight:raw_pasta',
      'farmersdelight:minced_beef',
      'farmersdelight:tomato_sauce',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:pasta_with_mutton_chop', [
      'farmersdelight:raw_pasta',
      'minecraft:cooked_mutton',
      'farmersdelight:tomato_sauce',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:vegetable_noodles', [
      'farmersdelight:raw_pasta',
      'farmersdelight:cabbage_leaf',
      'minecraft:carrot',
      'farmersdelight:onion',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:squid_ink_pasta', [
      'farmersdelight:raw_pasta',
      'minecraft:ink_sac',
      'farmersdelight:tomato_sauce',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:ratatouille', [
      'minecraft:beetroot',
      'minecraft:carrot',
      'farmersdelight:onion',
      'farmersdelight:tomato',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:steak_and_potatoes', [
      'minecraft:cooked_beef',
      'minecraft:baked_potato',
      'farmersdelight:onion',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:bacon_and_eggs', [
      'farmersdelight:cooked_bacon',
      'farmersdelight:cooked_bacon',
      'minecraft:egg',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:roasted_mutton_chops', [
      'minecraft:cooked_mutton',
      'minecraft:cooked_mutton',
      'minecraft:beetroot',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:grilled_salmon', [
      'minecraft:cooked_salmon',
      'farmersdelight:onion',
      'minecraft:sweet_berries',
      'minecraft:bowl'
    ], true)

    cmhFoodMixing('farmersdelight:stuffed_potato', [
      'minecraft:baked_potato',
      'farmersdelight:cabbage_leaf',
      'farmersdelight:cooked_bacon'
    ], true)

    cmhFoodMixing('farmersdelight:cabbage_rolls', [
      'farmersdelight:cabbage_leaf',
      'farmersdelight:cabbage_leaf',
      'farmersdelight:cooked_rice',
      'minecraft:bowl'
    ], true)

    cmhFoodCutting('4x farmersdelight:apple_pie_slice', 'farmersdelight:apple_pie', 'apple_pie_slices')
    cmhFoodCutting('4x farmersdelight:sweet_berry_cheesecake_slice', 'farmersdelight:sweet_berry_cheesecake', 'sweet_berry_cheesecake_slices')
    cmhFoodCutting('4x farmersdelight:chocolate_pie_slice', 'farmersdelight:chocolate_pie', 'chocolate_pie_slices')
  }
})
