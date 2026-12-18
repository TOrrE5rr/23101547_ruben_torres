function resumen(e) {
  const etapas = JSON.stringify(e.queryPlanner.winningPlan)
    .match(/"stage":"[A-Z_]+"/g)
    .map(x => x.split(":")[1].replace(/"/g, ""));
  const s = e.executionStats;
  return {
    etapas: etapas.join(" <- "),
    nReturned: s.nReturned,
    totalKeysExamined: s.totalKeysExamined,
    totalDocsExamined: s.totalDocsExamined,
    executionTimeMillis: s.executionTimeMillis
  };
}

const q = { "cliente.id": 3, fecha: { $gte: ISODate("2025-01-01") } };
resumen(db.pedidos.find(q).sort({ fecha: -1 }).explain("executionStats"))

db.pedidos.createIndex({ "cliente.id": 1, fecha: -1 })

resumen(db.pedidos.find(q).sort({ fecha: -1 }).explain("executionStats"))

db.pedidos.find(q, { fecha: 1, estado: 1, total: 1 }).sort({ fecha: -1 })

const q2 = { estado: "pendiente", total: { $gte: 3000 } };

db.pedidos.createIndex({ estado: 1, total: 1, fecha: -1 }, { name: "ers" })

resumen(db.pedidos.find(q2).sort({ fecha: -1 }).hint("ers").explain("executionStats"))

db.pedidos.createIndex({ estado: 1, fecha: -1, total: 1 }, { name: "esr" })

resumen(db.pedidos.find(q2).sort({ fecha: -1 }).hint("esr").explain("executionStats"))

db.pedidos.dropIndex("ers")

resumen(db.pedidos.find({ estado: "pendiente" }).hint("esr").explain("executionStats"))

resumen(db.pedidos.find({ estado: "pendiente" }).hint({ $natural: 1 }).explain("executionStats"))

resumen(db.pedidos.find({ estado: "entregado" }).hint("esr").explain("executionStats"))

resumen(db.pedidos.find({ estado: "entregado" }).hint({ $natural: 1 }).explain("executionStats"))
