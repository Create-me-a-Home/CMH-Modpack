// priority: 100

ServerEvents.recipes(event => {
  [
    'create_ironworks:compat/dreams_and_desires/crushing_coal_piece',
    'create_ironworks:compat/dreams_and_desires/raw_tin_exchange',
    'create_ironworks:compat/molten_metals/splashing/bronze_ingot_from_ceramic_mold',
    'create_ironworks:compat/molten_metals/splashing/bronze_ingot_from_metal_mold',
    'create_ironworks:compat/molten_metals/splashing/steel_ingot_from_ceramic_mold',
    'create_ironworks:compat/molten_metals/splashing/steel_ingot_from_metal_mold',
    'create_ironworks:compat/molten_metals/splashing/tin_ingot_from_ceramic_mold',
    'create_ironworks:compat/molten_metals/splashing/tin_ingot_from_metal_mold'
  ].forEach(id => event.remove({ id: id }))
})
