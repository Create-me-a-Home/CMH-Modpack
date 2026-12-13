// priority: 100

// Hybrid Delights cuts vanilla fish on the cutting board too; keep one recipe per fish.
ServerEvents.recipes(event => {
  if (!Platform.isLoaded('hybrid_delights')) return

  [
    // Same slices as Farmer's Delight plus roe, the only source of cod and salmon roe
    'farmersdelight:cutting/cod',
    'farmersdelight:cutting/salmon',
    // Pufferfish stays Ocean's Delight fugu; Hybrid Delights' slice still comes from the blowfish
    'hybrid_delights:cutting/pufferfish'
  ].forEach(id => event.remove({ id: id }))
})
