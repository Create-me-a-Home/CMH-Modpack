// priority: 95

global.cmhRecipes = event => {

  var has = mod => Platform.isLoaded(mod)
  var itemResult = value => {
    var match = String(value).match(/^(\d+)x\s+(.+)$/)
    return match ? { item: match[2], count: Number(match[1]) } : { item: value }
  }
  var itemIngredient = value => {
    var text = String(value)
    var match = text.match(/^(\d+)x\s+(.+)$/)
    var id = match ? match[2] : text
    var entry = id.startsWith('#') ? { tag: id.slice(1) } : { item: id }
    if (match) entry.count = Number(match[1])
    return entry
  }
  var fluidIngredient = fluid => ({
    fluid: fluid.id,
    amount: fluid.amount
  })
  var ingredient = value => value && value.id && value.amount
    ? fluidIngredient(value)
    : itemIngredient(value)
  var createRecipe = (type, result, ingredients, id, extra) => event.custom(Object.assign({
    type: `create:${type}`,
    ingredients: ingredients.map(ingredient),
    results: [itemResult(result)]
  }, extra || {})).id(id)
  var cmhKeyMap = keys => {
    var mapped = {}
    Object.entries(keys).forEach(entry => { mapped[entry[0]] = ingredient(entry[1]) })
    return mapped
  }
  var fluidResult = fluid => ({
    fluid: fluid.id,
    amount: fluid.amount
  })
  var recipeResult = value => value && value.id && value.amount
    ? fluidResult(value)
    : itemResult(value)
  var cmhCreateWrapper = (type, result, ingredients) => {
    var extra = {}
    var toJson = () => Object.assign({
      type: `create:${type}`,
      ingredients: ingredients.map(ingredient),
      results: Array.isArray(result) ? result.map(recipeResult) : [recipeResult(result)]
    }, extra)
    var api = {
      _json: toJson,
      id: id => {
        event.custom(toJson()).id(id)
        return api
      },
      heated: () => {
        extra.heatRequirement = 'heated'
        return api
      },
      superheated: () => {
        extra.heatRequirement = 'superheated'
        return api
      },
      processingTime: ticks => {
        extra.processingTime = ticks
        return api
      }
    }
    return api
  }
  var cmhCreate = {
    milling: (result, ingredients) => cmhCreateWrapper('milling', result, ingredients),
    mixing: (result, ingredients) => cmhCreateWrapper('mixing', result, ingredients),
    compacting: (result, ingredients) => cmhCreateWrapper('compacting', result, ingredients),
    cutting: (result, ingredients) => cmhCreateWrapper('cutting', result, ingredients),
    pressing: (result, ingredients) => cmhCreateWrapper('pressing', result, ingredients),
    filling: (result, ingredients) => cmhCreateWrapper('filling', result, ingredients),
    emptying: (result, input) => cmhCreateWrapper('emptying', result, [input]),
    deploying: (result, ingredients) => cmhCreateWrapper('deploying', result, ingredients),
    mechanical_crafting: (result, pattern, keys) => event.custom({
      type: 'create:mechanical_crafting',
      pattern: pattern,
      key: cmhKeyMap(keys),
      result: itemResult(result)
    }),
    sequenced_assembly: (results, input, sequence) => {
      var data = {
        type: 'create:sequenced_assembly',
        ingredient: ingredient(input),
        results: results.map(itemResult),
        sequence: sequence.map(step => step._json()),
        loops: 1,
        transitionalItem: itemResult('create:incomplete_precision_mechanism')
      }
      var api = {
        transitionalItem: item => {
          data.transitionalItem = itemResult(item)
          return api
        },
        loops: count => {
          data.loops = count
          return api
        },
        id: id => {
          event.custom(data).id(id)
          return api
        }
      }
      return api
    }
  }

  return {
    has: has,
    createRecipe: createRecipe,
    cmhCreate: cmhCreate
  }
}
