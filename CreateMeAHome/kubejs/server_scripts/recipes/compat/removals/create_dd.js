// priority: 100

ServerEvents.recipes(event => {
  [
    'create_dd:crafting/steel_block_from_compacting',
    'create_dd:crafting/steel_ingot_from_compacting',
    'create_dd:crafting/steel_ingot_from_decompacting',
    'create_dd:crafting/steel_nugget_from_decompacting',
    'create_dd:crafting/tin_block_from_compacting',
    'create_dd:crafting/tin_ingot_from_compacting',
    'create_dd:crafting/tin_ingot_from_decompacting',
    'create_dd:crafting/tin_nugget_from_decompacting'
  ].forEach(id => event.remove({ id: id }))
})
