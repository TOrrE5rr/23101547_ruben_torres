db.clientes.createIndex({ correo: "hashed" })

let h = db.clientes.find({ correo: "maria.garcia@example.test" }).explain("executionStats");
print(h.queryPlanner.winningPlan.inputStage.stage + " keys=" + h.executionStats.totalKeysExamined);

h = db.clientes.find({ correo: { $gte: "maria", $lt: "marib" } }).explain("executionStats");
print(h.queryPlanner.winningPlan.stage + " docs=" + h.executionStats.totalDocsExamined);

db.pedidos.createIndex({ fecha: 1 })

db.pedidos.aggregate([{ $indexStats: {} }, { $project: { _id: 0, name: 1, ops: "$accesses.ops" } }])

db.pedidos.stats({ scale: 1024 * 1024 }).indexSizes

db.pedidos.hideIndex("esr")

resumen(db.pedidos.find({ estado: "pendiente", total: { $gte: 3000 } }).sort({ fecha: -1 }).explain("executionStats"))

db.pedidos.unhideIndex("esr")

const c = db.serverStatus().wiredTiger.cache;
print("máximo MB: " + (c["maximum bytes configured"] / 1048576).toFixed(0) +
      " | en caché MB: " + (c["bytes currently in the cache"] / 1048576).toFixed(0) +
      " | páginas leídas a caché: " + c["pages read into cache"]);

db.pedidos.getIndexes().map(i => i.name)

db.sucursales.getIndexes().map(i => i.name)

db.clientes.getIndexes().map(i => i.name)
