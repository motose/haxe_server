import js.node.Http;
import js.node.Url;
import js.node.Querystring;

class Main {
    static function main() {
        var mysql:Dynamic = js.Lib.require('mysql');
        var config = {
            host: "127.0.0.1",
            user: "cocozip",
            password: "BB4-QerHVORyNIzr",
            database: "zipcode_db"
        };
        var pool = mysql.createPool(config);
        var port = 8116;

        Http.createServer(function(req, res) {
            var parsedUrl = Url.parse(req.url);
            var params = Querystring.parse(parsedUrl.query);
            
            var qAddr:String = params.get("addr") != null ? params.get("addr") : "";
            var qZip:String = params.get("q") != null ? params.get("q") : "";

            if (qAddr != "" || qZip != "") {
                var sql:String = "";
                var val:String = "";
                if (qAddr != "") {
                    sql = "SELECT * FROM zipcode WHERE CONCAT(prefectures, city, town) LIKE ? LIMIT 50";
                    val = '%${qAddr}%';
                } else {
                    sql = "SELECT * FROM zipcode WHERE zipcode LIKE ? LIMIT 50";
                    val = '${qZip}%';
                }

                pool.query(sql, [val], function(err, rows:Array<Dynamic>, fields) {
                    renderHtml(res, rows, qAddr, qZip);
                });
            } else {
                renderHtml(res, [], "", "");
            }
        }).listen(port);

        trace('Haxe Search Server running at http://127.0.0.1:${port}/');
    }

    static function renderHtml(res:js.node.http.ServerResponse, rows:Array<Dynamic>, qAddr:String, qZip:String) {
        res.writeHead(200, {"Content-Type": "text/html; charset=utf-8"});
        
        var rowHtml = "";
        if (rows.length > 0) {
            rowHtml = "<div class='card'><h2>検索結果</h2><table>";
            for (row in rows) {
                var r:Dynamic = row;
                var fullAddr = r.prefectures + r.city + r.town;
                var zipDisp = r.zipcode.substring(0, 3) + "-" + r.zipcode.substring(3);
                rowHtml += '
                    <tr>
                        <td><span style="font-family:monospace; font-weight:bold; color:#ec662c;">〒${zipDisp}</span></td>
                        <td><span style="font-size:1.1rem;">${fullAddr}</span></td>
                        <td>
                            <div class="btn-box">
                                <button onclick="openMap(\'${fullAddr}\')" class="action-btn maps-btn">MAP</button>
                                <button onclick="openAI(\'${fullAddr}\')" class="action-btn ai-btn">AI</button>
                            </div>
                        </td>
                    </tr>';
            }
            rowHtml += "</table></div>";
        } else if (qAddr != "" || qZip != "") {
            rowHtml = "<div class='card'>該当なし</div>";
        }

        var html = "
<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8'>
    <title>Haxe DB サービス</title>
    <link rel='icon' href='https://haxe.org/img/haxe-logo.svg' type='image/svg+xml'>
    <style>
body { margin: 0; font-family: sans-serif; background-color: #f0f2f5; }
        /* ヘッダーを黒に変更 */
        .header { background-color: #1a1a1a; color: white; padding: 0 20px; display: flex; align-items: center; justify-content: space-between; height: 65px; }
        .container { padding: 40px; max-width: 1000px; margin: 0 auto; }
        .search-row { display: flex; gap: 20px; margin-bottom: 20px; }
        .card { background: white; padding: 25px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); flex: 1; margin-bottom: 20px; }
        .btn-box { display: flex; gap: 8px; justify-content: flex-end; }
        .action-btn { display: inline-flex; align-items: center; gap: 6px; padding: 8px 14px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: bold; cursor: pointer; color: white; border: none; }
        .maps-btn { background-color: #ea4335; }
        .ai-btn { background-color: #10a37f; }
        input[type='text'] { width: 100%; box-sizing: border-box; padding: 12px; border: 1px solid #ddd; border-radius: 4px; }
        /* ボタンの色はHaxeオレンジを維持 */
        button.search-btn {
            width: 100%; padding: 12px; background-color: #ea8220; color: white; border: none; border-radius: 4px;
            cursor: pointer; font-weight: bold; margin-top: 10px; transition: background-color 0.2s;
        }
        button.search-btn:hover { background-color: #d67118; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        td { border-bottom: 1px solid #eee; padding: 12px; vertical-align: middle; }
        
        /* ナビゲーションボタンのスタイル */
        .nav-btn {
            display: inline-flex; align-items: center; padding: 6px 16px; margin-right: 12px;
            border-radius: 20px; text-decoration: none; font-size: 13px; font-weight: bold;
            color: white; border: 1px solid rgba(255, 255, 255, 0.4);
            background-color: rgba(255, 255, 255, 0.1); transition: all 0.2s ease;
        }
        .nav-btn:hover { background-color: white; color: #1a1a1a; transform: translateY(-1px); }
    </style>
    <script>
        function openMap(addr) { window.open('https://www.google.com/maps/search/' + encodeURIComponent(addr), '_blank'); }
        function openAI(addr) { window.open('https://chatgpt.com/?q=' + encodeURIComponent(addr + ' について詳しく教えて'), '_blank'); }
    </script>
</head>
<body>
    <div class='header'>
        <div style='display:flex; align-items:center;'>
            <img src='https://haxe.org/img/haxe-logo.svg' style='height:40px;margin-right:15px;' alt='Haxe'>
            <span style='font-size:2rem; font-weight:bold;'>Haxe DB サービス</span>
        </div>
        <div style='display:flex; align-items:center;'>
            <a href='https://ja.wikipedia.org/wiki/Haxe' target='_blank' class='nav-btn'>Info</a>
            <a href='/docs/readme.html' class='nav-btn'>ReadMe</a>
            <img src='https://sv1.etech21.net/assets/eTech21.png' style='height:35px;margin-right:10px;' alt='e-Tech21 Logo'>
            <span style='font-size:1.5rem;color:#eee;'>e-Tech21.net</span>
        </div>
    </div>
    <div class='container'>
        <div class='search-row'>
            <div class='card'>
                <h2>住所検索</h2>
                <form action='/' method='GET'>
                    <input type='text' name='addr' placeholder='さいたま市浦和区' value='" + qAddr + "'>
                    <button type='submit' class='search-btn'>住所から調べる</button>
                </form>
            </div>
            <div class='card'>
                <h2>郵便番号検索</h2>
                <form action='/' method='GET'>
                    <input type='text' name='q' placeholder='3300061' maxlength='7' value='" + qZip + "'>
                    <button type='submit' class='search-btn'>番号から調べる</button>
                </form>
            </div>
        </div>
        " + rowHtml + "
    </div>
</body>
</html>";
        res.end(html);
    }
}
