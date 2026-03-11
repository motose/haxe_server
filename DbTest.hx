import js.node.Http;

class DbTest {
    static function main() {
        // mysqlモジュールをDynamicとして取得し、型チェックを回避
        var mysql:Dynamic = js.Lib.require('mysql');

        var config = {
            host: "127.0.0.1",
            user: "cocozip",
            password: "BB4-QerHVORyNIzr",
            database: "zipcode_db"
        };

        var connection = mysql.createConnection(config);
        connection.connect();

        trace("--- ランダムに1レコード取得 ---");
        connection.query('SELECT * FROM zipcode ORDER BY RAND() LIMIT 1', function(err, results:Array<Dynamic>, fields) {
            if (err != null) {
                trace("Error: " + err);
                return;
            }
            if (results.length > 0) {
                // 配列の0番目を明示的にDynamic変数に入れる
                var r:Dynamic = results;
                Sys.println('Result: ${r.zipcode} ${r.prefectures}${r.city}${r.town}');
            }

            trace("--- 10レコード取得 ---");
            connection.query('SELECT * FROM zipcode LIMIT 10', function(err, results2:Array<Dynamic>, fields2) {
                if (err != null) throw err;

                for (row in results2) {
                    // 各行をDynamicとして扱う
                    var r:Dynamic = row;
                    Sys.println('${r.zipcode}: ${r.prefectures}${r.city}${r.town}');
                }
                connection.end();
            });
        });
    }
}
