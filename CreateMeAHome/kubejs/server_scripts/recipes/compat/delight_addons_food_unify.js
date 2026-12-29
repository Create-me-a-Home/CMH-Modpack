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
  ['moredelight:potato_salad', 'brewery:potato_salad', 'moredelight'],
  // Meadow demande son sel par #meadow:salt, qui contient déjà le sel d'Hexalia (par #c:salt) et garde le sel alpin.
  ['meadow:alpine_salt', 'hexalia:salt', 'meadow']
]

// Doublon → item gardé, quand les deux mods sont chargés (le namespace de l'item gardé est son mod).
function cmhActiveFoodMerges(isLoaded) {
  var merges = {}
  CMH_FOOD_MERGES.forEach(m => { if (isLoaded(m[2]) && isLoaded(m[1].split(':')[0])) merges[m[0]] = m[1] })
  return merges
}

// Remplace dans un JSON de recette les valeurs de chaîne égales à un doublon ; rend le nombre de remplacements.
function cmhMergeIds(node, merges) {
  var n = 0
  Object.keys(node).forEach(k => {
    var v = node[k]
    if (typeof v == 'string') {
      if (Object.prototype.hasOwnProperty.call(merges, v)) { node[k] = merges[v]; n++ }
    } else if (v && typeof v == 'object') n += cmhMergeIds(v, merges)
  })
  return n
}

// Tags d'items des jars qui contiennent un doublon sans son item gardé (scan du 29/12) : beaucoup de recettes
// demandent l'ingrédient par un tag. L'item gardé y entre, le doublon y reste pour les stocks déjà dans les mondes.
// KubeJS 6.5 joue ce script avant de charger les tags : la liste ne peut pas se calculer ici. Après une mise à jour
// de ces mods, relancer l'audit (/kubejs custom_command cmh_food_audit) et compléter la liste.
// Exclus : c:hidden_from_recipe_viewers (cacherait les items gardés), displaydelight:displayable et
// displaydelight:plate_displayable (jus de pomme de Vinery, brioche et sandwich se posent déjà, par Vinery et CMH Served Dishes).
var CMH_FOOD_TAGS = [
  ['c:dusts/salt', 'expandeddelight:ground_salt'],
  ['c:salt_dusts', 'expandeddelight:ground_salt'],
  ['c:bread_slice', 'moredelight:toast'],
  ['c:bread_slice/wheat', 'moredelight:toast'],
  ['supplementaries:cookies', 'moredelight:toast'],
  ['c:foods/grain', 'culturaldelights:corn_cob'],
  ['c:foods/grain/corn', 'culturaldelights:corn_cob'],
  ['c:foods/vegetables/corn', 'culturaldelights:corn_cob'],
  ['c:foods/seeds', 'culturaldelights:corn_kernels'],
  ['c:seeds/corn', 'culturaldelights:corn_kernels'],
  ['farmersdelight:wild_crops', 'culturaldelights:wild_corn'],
  ['c:juices', 'expandeddelight:apple_juice'],
  ['c:juices/apple', 'expandeddelight:apple_juice'],
  ['dehydration:hydrating_drinks', 'expandeddelight:apple_juice'],
  ['create:upright_on_belt', 'expandeddelight:apple_juice']
]

ServerEvents.tags('item', event => {
  var merges = cmhActiveFoodMerges(mod => Platform.isLoaded(mod))
  CMH_FOOD_TAGS.forEach(t => { if (merges[t[1]]) event.add(t[0], merges[t[1]]) })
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

  var merges = cmhActiveFoodMerges(has)
  global.cmhFoodMerges = merges
  Object.keys(merges).forEach(dup => {
    event.replaceInput({}, dup, merges[dup])
    event.replaceOutput({}, dup, merges[dup])
  })

  // replaceInput/replaceOutput ne touchent que les types vanilla : KubeJS 6 n'a pas de schéma pour la marmite,
  // le mélangeur, Meadow, etc. Pour ceux-là, on réécrit le JSON sur place (même id, enveloppes gardées).
  var start = Date.now()
  global.cmhFoodMerged = []
  var quoted = Object.keys(merges).map(id => '"' + id + '"')
  var cites = text => quoted.some(q => text.indexOf(q) >= 0)
  var byType = {}
  var rewritten = 0
  var left = 0
  event.forEachRecipe({}, r => {
    var type = String(r.getType())
    if (type.indexOf('minecraft:') == 0 || !r.json || !cites(String(r.json))) return
    // shortcut: le JSON passe par des nombres JS, un entier au-delà de 2^53 serait arrondi ; aucune recette visée n'en a.
    var json = JSON.parse(String(r.json))
    if (cmhMergeIds(json, merges) > 0) {
      r.json = JsonIO.parseRaw(JSON.stringify(json))
      r.save()
      global.cmhFoodMerged.push(r.getId())
      rewritten++
      byType[type] = (byType[type] || 0) + 1
    }
    if (cites(String(r.json))) {
      left++
      console.warn('CMH food merges: ' + r.getId() + ' cite encore un doublon')
    }
  })
  console.info('CMH food merges: ' + rewritten + ' recettes hors vanilla réécrites ' + JSON.stringify(byType)
    + ', ' + left + ' citent encore un doublon, en ' + (Date.now() - start) + ' ms')

  // Les sels alpins déjà récoltés restent utilisables (ajoutée après les remplacements, qui ne la touchent donc pas).
  if (has('meadow') && has('hexalia')) {
    event.shapeless('hexalia:salt', 'meadow:alpine_salt').id('cmh:alpine_salt_to_hexalia_salt')
  }
})

// Preuve sur les recettes finales, au démarrage du serveur (pas après un /reload) : chaque recette réécrite
// existe, et ni son résultat ni ses ingrédients à item unique ne sont un doublon (un tag qui garde un doublon,
// comme #meadow:salt, est voulu). Une ligne par recette donne ce que le type expose.
ServerEvents.loaded(event => {
  var merges = global.cmhFoodMerges
  var ids = global.cmhFoodMerged
  if (!merges || !ids) return
  var manager = event.server.getRecipeManager()
  var access = event.server.registryAccess()
  var isDup = id => Object.prototype.hasOwnProperty.call(merges, id)
  var ok = 0
  ids.forEach(id => {
    var recipe = manager.byKey(id).orElse(null)
    if (!recipe) { console.warn('CMH food merges, recette finale ' + id + ' : absente'); return }
    var dups = []
    var result = 'non lisible'
    try {
      var stack = recipe.getResultItem(access)
      result = !stack || stack.isEmpty() ? 'vide' : String(stack.id)
      if (isDup(result)) dups.push(result)
    } catch (e) { /* le type n'expose pas son résultat */ }
    var items = []
    recipe.getIngredients().forEach(ing => {
      var itemIds = ing.itemIds
      if (itemIds.size() != 1) return
      itemIds.forEach(item => {
        items.push(String(item))
        if (isDup(String(item))) dups.push(String(item))
      })
    })
    if (!dups.length) ok++
    var line = 'CMH food merges, recette finale ' + id + ' [' + recipe.getType() + '] : résultat ' + result
      + ', items seuls ' + items.join(' ') + (dups.length ? ', DOUBLON ' + dups.join(' ') : '')
    if (dups.length) console.warn(line)
    else console.info(line)
  })
  console.info('CMH food merges, recettes finales : ' + ok + '/' + ids.length + ' sans doublon')
})

// Audit à la demande (environ 17 s, d'où pas au démarrage) : /kubejs custom_command cmh_food_audit, aussi par RCON.
// Échec = un ingrédient qui accepte un doublon sans accepter son item gardé (tag à ajouter dans CMH_FOOD_TAGS).
ServerEvents.customCommand('cmh_food_audit', event => {
  var merges = global.cmhFoodMerges
  if (!merges) return
  var t0 = Date.now()
  var missing = {}
  var unreadable = 0
  Utils.server.getRecipeManager().getRecipes().forEach(recipe => {
    var id = String(recipe.getId())
    if (id == 'cmh:alpine_salt_to_hexalia_salt') return
    try {
      recipe.getIngredients().forEach(ing => {
        var accepted = {}
        ing.itemIds.forEach(item => { accepted[String(item)] = true })
        Object.keys(accepted).forEach(item => {
          if (Object.prototype.hasOwnProperty.call(merges, item) && !accepted[merges[item]]) missing[id + ' (' + item + ')'] = true
        })
      })
    } catch (e) { unreadable++ }
  })
  var bad = Object.keys(missing)
  console.info('CMH food merges, audit : ' + bad.length + ' ingrédients acceptent un doublon sans son item gardé, '
    + unreadable + ' recettes illisibles, en ' + (Date.now() - t0) + ' ms')
  bad.forEach(b => console.warn('CMH food merges, audit : ' + b))
})
