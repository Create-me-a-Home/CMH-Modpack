// Per-enchantment book textures (Even Better Enchants by Mythitorium, Apache-2.0: https://modrinth.com/resourcepack/even-better-enchants)
// without CIT Resewn: a client-only model property read by kubejs/assets/minecraft/models/item/enchanted_book.json.
// Values sit between two override thresholds (n/1000); 0 keeps the vanilla book (enchantment without a texture).
const CMH_BOOK_VALUES = {
  'minecraft:aqua_affinity': 0.0025,
  'minecraft:bane_of_arthropods': 0.0035,
  'minecraft:binding_curse': 0.0045,
  'minecraft:blast_protection': 0.0055,
  'minecraft:channeling': 0.0065,
  'minecraft:depth_strider': 0.0075,
  'minecraft:efficiency': 0.0085,
  'minecraft:feather_falling': 0.0095,
  'minecraft:fire_aspect': 0.0105,
  'minecraft:fire_protection': 0.0115,
  'minecraft:flame': 0.0125,
  'minecraft:fortune': 0.0135,
  'minecraft:frost_walker': 0.0145,
  'minecraft:impaling': 0.0155,
  'minecraft:infinity': 0.0165,
  'minecraft:knockback': 0.0175,
  'minecraft:looting': 0.0185,
  'minecraft:loyalty': 0.0195,
  'minecraft:luck_of_the_sea': 0.0205,
  'minecraft:lure': 0.0215,
  'minecraft:mending': 0.0225,
  'minecraft:multishot': 0.0235,
  'minecraft:piercing': 0.0245,
  'minecraft:power': 0.0255,
  'minecraft:projectile_protection': 0.0265,
  'minecraft:protection': 0.0275,
  'minecraft:punch': 0.0285,
  'minecraft:quick_charge': 0.0295,
  'minecraft:respiration': 0.0305,
  'minecraft:riptide': 0.0315,
  'minecraft:sharpness': 0.0325,
  'minecraft:silk_touch': 0.0335,
  'minecraft:smite': 0.0345,
  'minecraft:soul_speed': 0.0355,
  'minecraft:sweeping': 0.0365,
  'minecraft:swift_sneak': 0.0375,
  'minecraft:thorns': 0.0385,
  'minecraft:unbreaking': 0.0395,
  'minecraft:vanishing_curse': 0.0405,
  // Modded books: CMH textures in the same style, vanilla sprite as the motif.
  'betterarcheology:penetrating_strike': 0.0415,
  'betterarcheology:soaring_winds': 0.0425,
  'betterarcheology:tunneling': 0.0435,
  'clutter:greed': 0.0445,
  'clutter:necrosis': 0.0455,
  'create:capacity': 0.0465,
  'create:potato_recovery': 0.0475,
  'deeperdarker:catalysis': 0.0485,
  'deeperdarker:sculk_smite': 0.0495,
  'farmersdelight:backstabbing': 0.0505,
  'minecraft:lunge': 0.0515,
  'obscure_api:distance': 0.0525,
  'obscure_api:fast_spin': 0.0535,
  'obscure_api:mirror': 0.0545,
  'supplementaries:stasis': 0.0555,
  'things:retribution': 0.0565
}

ItemEvents.modelProperties(event => {
  event.register('minecraft:enchanted_book', 'cmh:enchanted_book', stack => {
    let ench = stack.enchantments
    if (ench.size() > 1) return 0.0015
    if (ench.isEmpty()) return 0
    return CMH_BOOK_VALUES[String(ench.keySet().iterator().next())] || 0
  })
})
