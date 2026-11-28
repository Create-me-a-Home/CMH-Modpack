// priority: 90

ServerEvents.recipes(event => {
  var cmh = global.cmhRecipes(event)
  var has = cmh.has
  var createRecipe = cmh.createRecipe
  var cmhCreate = cmh.cmhCreate

  if (has('create') && has('waterframes')) {
    event.remove({ output: 'waterframes:remote' })
    event.remove({ output: 'waterframes:frame' })
    event.remove({ output: 'waterframes:tv' })
    event.remove({ output: 'waterframes:big_tv' })
    event.remove({ output: 'waterframes:tv_box' })
    event.remove({ output: 'waterframes:projector' })

    cmhCreate.sequenced_assembly([
      'waterframes:remote'
    ], 'create:precision_mechanism', [
      cmhCreate.deploying('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism',
        'create:redstone_link'
      ]),
      cmhCreate.deploying('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism',
        'create:electron_tube'
      ]),
      cmhCreate.deploying('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism',
        'create:brass_sheet'
      ]),
      cmhCreate.pressing('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism'
      ])
    ]).transitionalItem('create:incomplete_precision_mechanism').loops(1)
      .id('cmh:synergy/waterframes/remote_from_radio_mechanism')

    cmhCreate.sequenced_assembly([
      'waterframes:frame'
    ], 'minecraft:tinted_glass', [
      cmhCreate.deploying('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism',
        'create:iron_sheet'
      ]),
      cmhCreate.deploying('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism',
        'create:electron_tube'
      ]),
      cmhCreate.pressing('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism'
      ]),
      cmhCreate.deploying('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism',
        'create:brass_sheet'
      ]),
      cmhCreate.pressing('create:incomplete_precision_mechanism', [
        'create:incomplete_precision_mechanism'
      ])
    ]).transitionalItem('create:incomplete_precision_mechanism').loops(1)
      .id('cmh:synergy/waterframes/frame_from_display_assembly')

    cmhCreate.mechanical_crafting('waterframes:tv', [
      ' E ',
      'AFA',
      ' R '
    ], {
      E: 'create:electron_tube',
      A: 'create:andesite_casing',
      F: 'waterframes:frame',
      R: 'waterframes:remote'
    }).id('cmh:synergy/waterframes/tv_from_cased_display')

    cmhCreate.mechanical_crafting('waterframes:big_tv', [
      'FTF',
      'BCB',
      'FRF'
    ], {
      F: 'waterframes:frame',
      T: 'waterframes:tv',
      B: 'create:brass_sheet',
      C: 'create:brass_casing',
      R: 'waterframes:remote'
    }).id('cmh:synergy/waterframes/big_tv_from_multi_display_array')

    cmhCreate.mechanical_crafting('waterframes:tv_box', [
      ' E ',
      'DCD',
      ' F '
    ], {
      E: 'create:electron_tube',
      D: 'create:display_link',
      C: 'create:brass_casing',
      F: 'waterframes:frame'
    }).id('cmh:synergy/waterframes/tv_box_from_signal_interface')

    cmhCreate.mechanical_crafting('waterframes:projector', [
      ' A ',
      'RCP',
      ' B '
    ], {
      A: 'minecraft:amethyst_shard',
      R: 'create:polished_rose_quartz',
      C: 'create:brass_casing',
      P: 'create:precision_mechanism',
      B: 'create:electron_tube'
    }).id('cmh:synergy/waterframes/projector_from_optical_mechanism')

    event.shaped('waterframes:remote', [
      ' R ',
      'PEE',
      'BS '
    ], {
      R: 'create:redstone_link',
      P: 'create:precision_mechanism',
      E: 'create:electron_tube',
      B: 'create:brass_sheet',
      S: 'create:iron_sheet'
    }).id('cmh:synergy/waterframes/remote_manual_radio_mechanism')

    event.shaped('waterframes:frame', [
      'SES',
      'BGB',
      'SPS'
    ], {
      S: 'create:iron_sheet',
      E: 'create:electron_tube',
      B: 'create:brass_sheet',
      G: 'minecraft:tinted_glass',
      P: 'create:precision_mechanism'
    }).id('cmh:synergy/waterframes/frame_manual_display_assembly')

    event.shaped('waterframes:tv', [
      ' E ',
      'AFA',
      ' R '
    ], {
      E: 'create:electron_tube',
      A: 'create:andesite_casing',
      F: 'waterframes:frame',
      R: 'waterframes:remote'
    }).id('cmh:synergy/waterframes/tv_manual_cased_display')

    event.shaped('waterframes:big_tv', [
      'FTF',
      'BCB',
      'FRF'
    ], {
      F: 'waterframes:frame',
      T: 'waterframes:tv',
      B: 'create:brass_sheet',
      C: 'create:brass_casing',
      R: 'waterframes:remote'
    }).id('cmh:synergy/waterframes/big_tv_manual_display_array')

    event.shaped('waterframes:tv_box', [
      ' E ',
      'DCD',
      ' F '
    ], {
      E: 'create:electron_tube',
      D: 'create:display_link',
      C: 'create:brass_casing',
      F: 'waterframes:frame'
    }).id('cmh:synergy/waterframes/tv_box_manual_signal_interface')

    event.shaped('waterframes:projector', [
      'ARA',
      'CPC',
      ' E '
    ], {
      A: 'minecraft:amethyst_shard',
      R: 'create:polished_rose_quartz',
      C: 'create:brass_casing',
      P: 'create:precision_mechanism',
      E: 'create:electron_tube'
    }).id('cmh:synergy/waterframes/projector_manual_optical_mechanism')
  }
})
