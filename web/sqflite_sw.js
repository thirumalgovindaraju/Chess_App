importScripts('https://cdn.jsdelivr.net/npm/sql.js@1.8.0/dist/sql-wasm.js');

var db;
var stmt;

self.addEventListener('message', function(e) {
  var data = e.data;

  switch(data.method) {
    case 'openDatabase':
      initSqlJs().then(function(SQL) {
        db = new SQL.Database();
        self.postMessage({id: data.id, result: true});
      });
      break;

    case 'execute':
      try {
        db.run(data.sql);
        self.postMessage({id: data.id, result: true});
      } catch(e) {
        self.postMessage({id: data.id, error: e.message});
      }
      break;

    case 'query':
      try {
        stmt = db.prepare(data.sql);
        var results = [];
        while(stmt.step()) {
          results.push(stmt.getAsObject());
        }
        stmt.free();
        self.postMessage({id: data.id, result: results});
      } catch(e) {
        self.postMessage({id: data.id, error: e.message});
      }
      break;
  }
});