

const st = db.stats({ scale: 1048576 });
printjson({ objetos: st.objects, datos_MB: st.dataSize.toFixed(1), almacenamiento_MB: st.storageSize.toFixed(1), indices_MB: st.indexSize.toFixed(1) });
const s = db.serverStatus();
printjson({ uptime_s: s.uptime, conexiones: s.connections.current, disponibles: s.connections.available,
            insert: s.opcounters.insert, query: s.opcounters.query, update: s.opcounters.update });

// Consola 1
db.pedidos.find({ $where: "sleep(100); return this.estado == 'pendiente';" }).limit(40).toArray()

// Consola 2 mientras la primera sigue activa
db.currentOp({ active: true, secs_running: { $gte: 1 }, ns: "comercial_desempeno.pedidos" })

