// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has

  if (has('create') && has('immersive_aircraft') && has('immersive_machinery')) {
    event.remove({ output: 'immersive_machinery:iron_drill' })
    event.remove({ output: 'immersive_machinery:redstone_mechanism' })
    event.remove({ output: 'immersive_machinery:copperfin' })
    event.remove({ output: 'immersive_machinery:redstone_sheep' })
    event.remove({ output: 'immersive_machinery:bamboo_bee' })

    event.shaped('immersive_machinery:iron_drill', [
      ' A ',
      'SBS',
      'III'
    ], {
      A: 'create:andesite_alloy',
      S: 'create:shaft',
      B: 'minecraft:iron_block',
      I: 'minecraft:iron_ingot'
    }).id('cmh:synergy/machinery/iron_drill_from_create_parts')

    event.shapeless('immersive_machinery:redstone_mechanism', [
      'create:electron_tube',
      'create:precision_mechanism',
      'minecraft:comparator',
      'minecraft:repeater',
      'minecraft:redstone',
      'minecraft:copper_ingot'
    ]).id('cmh:synergy/machinery/redstone_mechanism_from_create_parts')

    event.shaped('immersive_machinery:copperfin', [
      'CGC',
      'GWP',
      'CEC'
    ], {
      C: 'minecraft:copper_ingot',
      G: 'minecraft:glass',
      W: 'minecraft:conduit',
      P: 'immersive_aircraft:propeller',
      E: 'immersive_aircraft:engine'
    }).id('cmh:synergy/machinery/copperfin_from_aircraft_parts')

    event.shaped('immersive_machinery:redstone_sheep', [
      'RER',
      'HPH',
      'SWS'
    ], {
      R: 'immersive_machinery:redstone_mechanism',
      E: 'immersive_aircraft:engine',
      H: 'immersive_aircraft:hull',
      P: 'immersive_aircraft:propeller',
      S: 'create:shaft',
      W: '#minecraft:wool'
    }).id('cmh:synergy/machinery/redstone_sheep_from_aircraft_parts')

    event.shaped('immersive_machinery:bamboo_bee', [
      'BRB',
      'AQA',
      'BRB'
    ], {
      B: 'minecraft:bamboo',
      R: 'immersive_machinery:redstone_mechanism',
      A: 'create:andesite_alloy',
      Q: 'immersive_aircraft:quadrocopter'
    }).id('cmh:synergy/machinery/bamboo_bee_from_quadrocopter')
  }

  if (has('create') && has('immersive_aircraft') && has('immersive_machinery') && has('create_ironworks')) {
    event.remove({ output: 'immersive_machinery:tunnel_digger' })

    event.shaped('immersive_machinery:tunnel_digger', [
      'SGS',
      'IED',
      'RRR'
    ], {
      S: 'create_ironworks:steel_ingot',
      G: 'immersive_aircraft:industrial_gears',
      I: 'minecraft:iron_block',
      E: 'immersive_aircraft:engine',
      D: 'immersive_machinery:iron_drill',
      R: 'minecraft:rail'
    }).id('cmh:synergy/machinery/tunnel_digger_from_steel_frame')
  }
})
