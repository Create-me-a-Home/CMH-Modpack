// priority: 80

// Alex's Caves Continued: the biome treat reports itself as food but has no food component, so any mod that reads
// the food values of every item throws a NullPointerException (Obscure API's tooltip did, until 1.2.0-beta.4).
// Alex's Caves' own mixin still decides what eating it does; these are its ACFoods.BIOME_TREAT values.
ItemEvents.modification(event => {
  event.modify('alexscaves:biome_treat', item => {
    // KubeJS 6 on Fabric exposes this as a method only: `item.foodProperties = ...` fails at startup.
    item.setFoodProperties(food => {
      food.hunger(20)
      food.saturation(0.1)
    })
  })
})
