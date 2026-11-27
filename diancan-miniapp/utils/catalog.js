const { getCategoryList, getDishList } = require('../api/dish');

let catalogRequest;

function loadCatalog() {
  if (!catalogRequest) {
    catalogRequest = Promise.all([getCategoryList(), getDishList()]).then(([categories, groups]) => {
      const byId = {};
      const sections = categories.map(category => {
        const id = String(category.id);
        const dishes = (groups[id] || []).map(dish => {
          const item = { ...dish, id: String(dish.id), categoryId: id };
          byId[item.id] = item;
          return item;
        });
        return { ...category, id, dishes };
      });
      return { sections, byId };
    }).catch(error => {
      catalogRequest = null;
      throw error;
    });
  }
  return catalogRequest;
}

function localized(model, field, lang) {
  return (lang === 'en' && model[field + 'En']) || model[field] || '';
}

module.exports = { loadCatalog, localized };
