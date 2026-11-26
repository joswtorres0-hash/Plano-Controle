import 'dart:io';

import 'package:mysql1/mysql1.dart';

class Conexao {
  Future<MySqlConnection> abrir() async {
    return await MySqlConnection.connect(
      ConnectionSettings(
        host: 'localhost',
        port: 3306,
        user: 'root',
        password: Platform.environment['MYSQL_PASSWORD'] ?? '' ,
        db: 'plano_controle',
      ),
    );
  }
}
