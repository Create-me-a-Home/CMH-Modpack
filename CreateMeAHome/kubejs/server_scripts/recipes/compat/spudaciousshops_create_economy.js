// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('spuds_shops')) {
    var shopCurrency = has('numismatic-overhaul')
      ? 'numismatic-overhaul:bronze_coin'
      : 'minecraft:gold_nugget'

    var shopWoods = [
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
    var shopColors = [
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

    event.remove({ output: 'spudaciousshops:crate_shop' })
    event.remove({ output: 'spudaciousshops:hook_shop' })
    event.remove({ output: 'spudaciousshops:rug_shop' })
    event.remove({ output: 'spudaciousshops:contract_scroll' })

    event.shaped('spudaciousshops:crate_shop', [
      ' B ',
      'BCB',
      'SN '
    ], {
      B: 'minecraft:barrel',
      C: 'create:brass_sheet',
      S: 'create:stockpile_switch',
      N: shopCurrency
    }).id('cmh:synergy/economy/crate_shop_from_stockpile_switch')

    event.shaped('spudaciousshops:hook_shop', [
      ' H ',
      'CCC',
      ' F '
    ], {
      H: 'minecraft:chain',
      C: 'minecraft:chest',
      F: 'create:brass_funnel'
    }).id('cmh:synergy/economy/hook_shop_from_brass_funnel')

    event.shaped('spudaciousshops:rug_shop', [
      ' B ',
      'GRG',
      'CCC'
    ], {
      B: 'create:brass_sheet',
      G: 'minecraft:gold_nugget',
      R: 'minecraft:red_carpet',
      C: 'minecraft:chest'
    }).id('cmh:synergy/economy/rug_shop_from_brass_sheet')

    event.shapeless('spudaciousshops:contract_scroll', [
      'minecraft:paper',
      'minecraft:feather',
      'create:clipboard',
      'minecraft:gold_nugget',
      'create:brass_sheet'
    ]).id('cmh:synergy/economy/contract_scroll_from_clipboard')

    shopWoods.forEach(wood => {
      event.remove({ output: `spudaciousshops:shelf_shop_${wood}` })

      event.shaped(`spudaciousshops:shelf_shop_${wood}`, [
        'CCC',
        'SFS',
        'CBC'
      ], {
        C: 'minecraft:chest',
        S: `minecraft:${wood}_slab`,
        F: 'create:brass_funnel',
        B: 'create:brass_sheet'
      }).id(`cmh:synergy/economy/shelf_shop_${wood}_from_brass_funnel`)

      shopColors.forEach(color => {
        event.remove({ output: `spudaciousshops:shop_${wood}_${color}` })

        event.shaped(`spudaciousshops:shop_${wood}_${color}`, [
          ' G ',
          'PWP',
          'CFC'
        ], {
          G: 'minecraft:glass',
          P: `minecraft:${wood}_planks`,
          W: `minecraft:${color}_wool`,
          C: 'minecraft:chest',
          F: 'create:brass_funnel'
        }).id(`cmh:synergy/economy/shop_${wood}_${color}_from_brass_funnel`)
      })
    })
  }
})
