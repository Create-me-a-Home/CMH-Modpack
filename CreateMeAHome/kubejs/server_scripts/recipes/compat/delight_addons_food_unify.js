// priority: 70
// Expanded, Cultural et More Delight : leurs doublons deviennent l'item déjà présent dans le pack,
// en ingrédient comme en résultat. Les doublons sont cachés dans EMI (c:hidden_from_recipe_viewers).
// Étude : CMH Internals/docs/pack/evaluation-mods-cuisine.md

var CMH_FOOD_MERGES = [
  ['expandeddelight:ground_salt', 'hexalia:salt', 'expandeddelight'],
  ['expandeddelight:salt_rock', 'hexalia:salt', 'expandeddelight'],
  ['hybrid_delights:salt', 'hexalia:salt', 'hybrid_delights'],
  ['expandeddelight:cheese_wheel', 'meadow:cheese_block', 'expandeddelight'],
  ['expandeddelight:cheese_slice', 'meadow:piece_of_cheese', 'expandeddelight'],
  ['expandeddelight:cheese_sandwich', 'meadow:cheese_sandwich', 'expandeddelight'],
  ['expandeddelight:sweet_roll', 'create:sweet_roll', 'expandeddelight'],
  ['expandeddelight:apple_juice', 'vinery:apple_juice', 'expandeddelight'],
  ['culturaldelights:corn_cob', 'farm_and_charm:corn', 'culturaldelights'],
  ['culturaldelights:corn_kernels', 'farm_and_charm:kernels', 'culturaldelights'],
  ['culturaldelights:wild_corn', 'farm_and_charm:wild_corn', 'culturaldelights'],
  ['moredelight:toast', 'bakery:toast', 'moredelight'],
  ['moredelight:mashed_potatoes', 'brewery:mashed_potatoes', 'moredelight'],
  ['moredelight:potato_salad', 'brewery:potato_salad', 'moredelight']
]

ServerEvents.tags('item', event => {
  // Les recettes d'Expanded Delight demandent le sel par ces tags.
  if (Platform.isLoaded('hexalia') && Platform.isLoaded('expandeddelight')) {
    event.add('c:dusts/salt', 'hexalia:salt')
    event.add('c:salt_dusts', 'hexalia:salt')
  }
  // Every Compat puts the fruiting avocado leaves block, which has no item, in this Chipped item tag,
  // so the whole tag failed to load. Fruiting leaves are only a stage of the tree: nothing to group.
  if (Platform.isLoaded('everycomp') && Platform.isLoaded('culturaldelights')) {
    event.removeAll('everycomp:ch/culturaldelights/fruiting_avocado_leaves')
  }
})

ServerEvents.recipes(event => {
  var has = global.cmhRecipes(event).has

  if (has('expandeddelight')) {
    // Une fois fusionnés, ces broyages donneraient du sel à partir de sel.
    event.remove({ id: 'expandeddelight:create/crushing/ground_salt' })
    event.remove({ id: 'expandeddelight:create/milling/ground_salt' })
    // Le fromage passe par l'affinage de Meadow, pas par le mélangeur.
    event.remove({ id: 'expandeddelight:create/mixing/cheese_wheel_glow_berries' })
    event.remove({ id: 'expandeddelight:create/mixing/cheese_wheel_sweet_berries' })
  }
  if (has('culturaldelights')) {
    // Le maïs se range dans le sac de maïs de Farm & Charm.
    event.remove({ output: 'culturaldelights:corn_cob_crate' })
    event.remove({ input: 'culturaldelights:corn_cob_crate' })
  }

  CMH_FOOD_MERGES.forEach(m => {
    if (!has(m[2])) return
    event.replaceInput({}, m[0], m[1])
    event.replaceOutput({}, m[0], m[1])
  })
})
