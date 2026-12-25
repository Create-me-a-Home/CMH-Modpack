// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('numismatic-overhaul')) {
    event.remove({ output: 'numismatic-overhaul:shop' })
    event.remove({ output: 'numismatic-overhaul:piggy_bank' })
    event.remove({ output: 'numismatic-overhaul:pawn_shop' })

    event.shaped('numismatic-overhaul:shop', [
      'BGB',
      'OCO'
    ], {
      B: 'create:brass_sheet',
      G: 'minecraft:gold_ingot',
      O: '#minecraft:planks',
      C: 'minecraft:chest'
    }).id('cmh:synergy/economy/numismatic_shop_from_brass_sheet')

    // The pawn shop buys items from players out of its own purse: the shop's recipe, with the silver coin it asks for.
    event.shaped('numismatic-overhaul:pawn_shop', [
      'BSB',
      'OCO'
    ], {
      B: 'create:brass_sheet',
      S: 'numismatic-overhaul:silver_coin',
      O: '#minecraft:planks',
      C: 'minecraft:chest'
    }).id('cmh:synergy/economy/numismatic_pawn_shop_from_brass_sheet')

    event.shaped('numismatic-overhaul:piggy_bank', [
      'B',
      'C',
      'F'
    ], {
      B: 'create:brass_nugget',
      C: 'numismatic-overhaul:bronze_coin',
      F: 'minecraft:flower_pot'
    }).id('cmh:synergy/economy/piggy_bank_from_brass_nugget')
  }
})
