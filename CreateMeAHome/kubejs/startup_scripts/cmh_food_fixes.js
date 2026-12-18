// priority: 80

// Alex's Caves Continued: the biome treat reports itself as food but has no food component, and Obscure API's
// tooltip (added to every item) then throws a NullPointerException. Alex's Caves' own mixin still decides what
// eating it does; these are its ACFoods.BIOME_TREAT values.
ItemEvents.modification(event => {
  event.modify('alexscaves:biome_treat', item => {
    // KubeJS 6 on Fabric exposes this as a method only: `item.foodProperties = ...` fails at startup.
    item.setFoodProperties(food => {
      food.hunger(20)
      food.saturation(0.1)
    })
  })
})
