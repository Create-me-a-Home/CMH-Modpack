// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('createdeco')) {
    cmhCreate.cutting('4x createdeco:iron_window_pane', [
      'minecraft:iron_bars'
    ]).id('cmh:synergy/deco/iron_window_panes_from_sawing_bars')

    cmhCreate.cutting('4x createdeco:copper_window_pane', [
      'minecraft:copper_ingot'
    ]).id('cmh:synergy/deco/copper_window_panes_from_sawing_ingot')

    event.stonecutting('createdeco:iron_window_pane', 'minecraft:iron_bars')
      .id('cmh:synergy/deco/iron_window_pane_from_stonecutting_bars')
  }
})
