// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('niftycarts')) {
    var cartWoods = [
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

    event.remove({ output: 'niftycarts:wheel' })

    event.shaped('2x niftycarts:wheel', [
      ' S ',
      'SAS',
      ' S '
    ], {
      S: 'minecraft:stick',
      A: 'create:shaft'
    }).id('cmh:synergy/transport/nifty_wheels_from_create_shaft')

    cartWoods.forEach(wood => {
      var strippedLog = wood === 'crimson' || wood === 'warped'
        ? `minecraft:stripped_${wood}_stem`
        : wood === 'bamboo'
          ? 'minecraft:bamboo_block'
          : `minecraft:stripped_${wood}_log`

      event.remove({ output: `niftycarts:${wood}_hand_cart` })
      event.remove({ output: `niftycarts:${wood}_wagon` })
      event.remove({ output: `niftycarts:${wood}_supply_cart` })
      event.remove({ output: `niftycarts:${wood}_animal_cart` })
      event.remove({ output: `niftycarts:${wood}_plow` })
      event.remove({ output: `niftycarts:${wood}_reaper` })
      event.remove({ output: `niftycarts:${wood}_seed_drill` })

      event.shaped(`niftycarts:${wood}_hand_cart`, [
        'PCP',
        'WSW'
      ], {
        P: `minecraft:${wood}_planks`,
        C: 'minecraft:chest',
        W: 'niftycarts:wheel',
        S: 'create:shaft'
      }).id(`cmh:synergy/transport/nifty_${wood}_hand_cart`)

      event.shaped(`niftycarts:${wood}_wagon`, [
        'LLL',
        'WSW',
        'WPW'
      ], {
        L: strippedLog,
        W: 'niftycarts:wheel',
        S: 'create:shaft',
        P: `minecraft:${wood}_planks`
      }).id(`cmh:synergy/transport/nifty_${wood}_wagon`)

      cmhCreate.deploying(`niftycarts:${wood}_supply_cart`, [
        `niftycarts:${wood}_hand_cart`,
        'minecraft:chest'
      ]).id(`cmh:synergy/transport/nifty_${wood}_supply_cart_from_deploying_chest`)

      cmhCreate.deploying(`niftycarts:${wood}_animal_cart`, [
        `niftycarts:${wood}_hand_cart`,
        'minecraft:lead'
      ]).id(`cmh:synergy/transport/nifty_${wood}_animal_cart_from_deploying_lead`)

      cmhCreate.deploying(`niftycarts:${wood}_plow`, [
        `niftycarts:${wood}_hand_cart`,
        'create:iron_sheet'
      ]).id(`cmh:synergy/transport/nifty_${wood}_plow_from_deploying_blade`)

      cmhCreate.deploying(`niftycarts:${wood}_reaper`, [
        `niftycarts:${wood}_hand_cart`,
        'create:mechanical_saw'
      ]).id(`cmh:synergy/transport/nifty_${wood}_reaper_from_deploying_saw`)

      cmhCreate.deploying(`niftycarts:${wood}_seed_drill`, [
        `niftycarts:${wood}_hand_cart`,
        'create:chute'
      ]).id(`cmh:synergy/transport/nifty_${wood}_seed_drill_from_deploying_chute`)
    })
  }
})
