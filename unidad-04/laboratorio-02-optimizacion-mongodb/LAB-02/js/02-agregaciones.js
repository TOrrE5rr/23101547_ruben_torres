const marzo = { fecha: { $gte: ISODate("2025-03-01"), $lt: ISODate("2025-04-01") }, estado: "entregado" };
let t0 = Date.now();
db.pedidos.aggregate([
  { $match: marzo },
  { $group: { _id: "$cliente.ciudad", pedidos: { $sum: 1 }, ventas: { $sum: "$total" } } },
  { $sort: { ventas: -1 } }
]).toArray();
print("ms: " + (Date.now() - t0));

db.pedidos.explain("executionStats").aggregate([
  { $match: marzo },
  { $group: { _id: "$cliente.ciudad", ventas: { $sum: "$total" } } }
])

t0 = Date.now();
db.pedidos.aggregate([
  { $group: { _id: { ciudad: "$cliente.ciudad",
                     mes: { $dateToString: { format: "%Y-%m", date: "$fecha" } },
                     estado: "$estado" },
              ventas: { $sum: "$total" } } },
  { $match: { "_id.mes": "2025-03", "_id.estado": "entregado" } }
]).toArray();
print("ms: " + (Date.now() - t0));

t0 = Date.now();
db.pedidos.aggregate([
  { $match: marzo },
  { $lookup: { from: "clientes", localField: "cliente.id", foreignField: "_id", as: "c" } },
  { $unwind: "$c" },
  { $group: { _id: "$c.ciudad", pedidos: { $sum: 1 }, ventas: { $sum: "$total" } } },
  { $sort: { ventas: -1 } }
]).toArray();
print("ms: " + (Date.now() - t0));

db.sucursales.find({ ubicacion: { $near: { $geometry: { type: "Point", coordinates: [-107.62, 24.78] } } } })

db.sucursales.createIndex({ ubicacion: "2dsphere" })

db.sucursales.aggregate([
  { $geoNear: { near: { type: "Point", coordinates: [-107.62, 24.78] }, distanceField: "metros", spherical: true } },
  { $project: { _id: 0, nombre: 1, km: { $round: [{ $divide: ["$metros", 1000] }, 1] } } }
])
