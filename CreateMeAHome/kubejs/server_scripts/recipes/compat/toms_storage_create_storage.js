// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('toms_storage')) {
    event.remove({ output: 'toms_storage:ts.inventory_cable' })
    event.remove({ output: 'toms_storage:ts.inventory_cable_connector' })
    event.remove({ output: 'toms_storage:ts.inventory_cable_connector_filtered' })
    event.remove({ output: 'toms_storage:ts.inventory_connector' })
    event.remove({ output: 'toms_storage:ts.inventory_hopper_basic' })
    event.remove({ output: 'toms_storage:ts.inventory_proxy' })
    event.remove({ output: 'toms_storage:ts.storage_terminal' })
    event.remove({ output: 'toms_storage:ts.crafting_terminal' })
    event.remove({ output: 'toms_storage:ts.wireless_terminal' })
    event.remove({ output: 'toms_storage:ts.adv_wireless_terminal' })
    event.remove({ output: 'toms_storage:ts.item_filter' })
    event.remove({ output: 'toms_storage:ts.polymorphic_item_filter' })
    event.remove({ output: 'toms_storage:ts.tag_item_filter' })
    event.remove({ output: 'toms_storage:ts.level_emitter' })

    event.shaped('8x toms_storage:ts.inventory_cable', [
      'AAA',
      'PCP',
      'AAA'
    ], {
      A: 'create:andesite_alloy',
      P: '#minecraft:planks',
      C: 'minecraft:chest'
    }).id('cmh:synergy/storage/toms_inventory_cable')

    event.shaped('toms_storage:ts.inventory_cable_connector', [
      'BCB',
      'FEF',
      'BCB'
    ], {
      B: 'create:brass_sheet',
      C: 'toms_storage:ts.inventory_cable',
      F: 'create:brass_funnel',
      E: 'create:electron_tube'
    }).id('cmh:synergy/storage/toms_inventory_cable_connector')

    event.shaped('toms_storage:ts.inventory_cable_connector_filtered', [
      ' I ',
      'FCF',
      ' R '
    ], {
      I: 'toms_storage:ts.item_filter',
      F: 'create:filter',
      C: 'toms_storage:ts.inventory_cable_connector',
      R: 'minecraft:redstone'
    }).id('cmh:synergy/storage/toms_filtered_cable_connector')

    event.shaped('toms_storage:ts.inventory_connector', [
      'BCB',
      'FPF',
      'BEB'
    ], {
      B: 'create:brass_sheet',
      C: 'minecraft:chest',
      F: 'create:brass_funnel',
      P: 'create:precision_mechanism',
      E: 'minecraft:ender_pearl'
    }).id('cmh:synergy/storage/toms_inventory_connector')

    event.shaped('toms_storage:ts.inventory_hopper_basic', [
      ' C ',
      'BHB',
      ' A '
    ], {
      C: 'toms_storage:ts.inventory_cable',
      B: 'create:brass_sheet',
      H: 'minecraft:hopper',
      A: 'create:andesite_funnel'
    }).id('cmh:synergy/storage/toms_inventory_hopper_basic')

    event.shaped('toms_storage:ts.inventory_proxy', [
      'ACA',
      'CTC',
      'ACA'
    ], {
      A: 'create:andesite_alloy',
      C: 'toms_storage:ts.inventory_cable',
      T: '#minecraft:trapdoors'
    }).id('cmh:synergy/storage/toms_inventory_proxy')

    event.shaped('toms_storage:ts.storage_terminal', [
      'BGB',
      'ETE',
      'BCB'
    ], {
      B: 'create:brass_sheet',
      G: 'minecraft:glass',
      E: 'create:electron_tube',
      T: 'create:display_link',
      C: 'minecraft:chest'
    }).id('cmh:synergy/storage/toms_storage_terminal')

    event.shaped('toms_storage:ts.crafting_terminal', [
      ' C ',
      'STS',
      ' P '
    ], {
      C: 'minecraft:crafting_table',
      S: 'create:brass_sheet',
      T: 'toms_storage:ts.storage_terminal',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/toms_crafting_terminal')

    event.shaped('toms_storage:ts.wireless_terminal', [
      ' S ',
      'ETE',
      ' P '
    ], {
      S: 'minecraft:spyglass',
      E: 'minecraft:ender_pearl',
      T: 'toms_storage:ts.storage_terminal',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/toms_wireless_terminal')

    event.shaped('toms_storage:ts.adv_wireless_terminal', [
      ' N ',
      'BTB',
      ' P '
    ], {
      N: 'minecraft:netherite_ingot',
      B: 'create:brass_sheet',
      T: 'toms_storage:ts.wireless_terminal',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/storage/toms_advanced_wireless_terminal')

    event.shaped('toms_storage:ts.item_filter', [
      ' R ',
      'SFS',
      ' R '
    ], {
      R: 'minecraft:redstone',
      S: 'minecraft:stick',
      F: 'create:filter'
    }).id('cmh:synergy/storage/toms_item_filter')

    event.shaped('toms_storage:ts.polymorphic_item_filter', [
      ' B ',
      'IFI',
      ' R '
    ], {
      B: 'create:brass_sheet',
      I: 'minecraft:iron_ingot',
      F: 'toms_storage:ts.item_filter',
      R: 'minecraft:redstone'
    }).id('cmh:synergy/storage/toms_polymorphic_item_filter')

    if (has('labels')) {
      event.shaped('toms_storage:ts.tag_item_filter', [
        ' L ',
        'PFP',
        ' R '
      ], {
        L: 'labels:label',
        P: 'minecraft:paper',
        F: 'toms_storage:ts.item_filter',
        R: 'minecraft:redstone'
      }).id('cmh:synergy/storage/toms_tag_item_filter')
    }

    event.shaped('toms_storage:ts.level_emitter', [
      ' R ',
      'ETE',
      ' C '
    ], {
      R: 'minecraft:redstone_torch',
      E: 'create:electron_tube',
      T: 'toms_storage:ts.inventory_cable',
      C: 'minecraft:comparator'
    }).id('cmh:synergy/storage/toms_level_emitter')
  }
})
