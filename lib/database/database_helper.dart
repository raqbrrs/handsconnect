import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/sinal.dart';
import '../models/post_comunidade.dart';
import '../models/videoaula.dart';
import '../models/progresso.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get database async => _db ??= await _initDB('hands_connect.db');

  Future<Database> _initDB(String name) async {
    final path = join(await getDatabasesPath(), name);
    return openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int v) async {
    await db.execute('''CREATE TABLE sinais(
      id INTEGER PRIMARY KEY AUTOINCREMENT, palavra TEXT NOT NULL,
      descricao TEXT NOT NULL, emoji TEXT NOT NULL, categoria TEXT NOT NULL,
      instrucao TEXT NOT NULL, favorito INTEGER NOT NULL DEFAULT 0,
      criado_em TEXT NOT NULL)''');

    await db.execute('''CREATE TABLE posts(
      id INTEGER PRIMARY KEY AUTOINCREMENT, autor TEXT NOT NULL,
      avatar TEXT NOT NULL, conteudo TEXT NOT NULL,
      curtidas INTEGER NOT NULL DEFAULT 0, comentarios INTEGER NOT NULL DEFAULT 0,
      tempo TEXT NOT NULL, criado_em TEXT NOT NULL)''');

    await db.execute('''CREATE TABLE videoaulas(
      id INTEGER PRIMARY KEY AUTOINCREMENT, titulo TEXT NOT NULL,
      duracao TEXT NOT NULL, nivel TEXT NOT NULL, emoji TEXT NOT NULL,
      estrelas INTEGER NOT NULL DEFAULT 0, concluida INTEGER NOT NULL DEFAULT 0,
      bloqueada INTEGER NOT NULL DEFAULT 0, criado_em TEXT NOT NULL)''');

    await db.execute('''CREATE TABLE progresso(
      id INTEGER PRIMARY KEY AUTOINCREMENT, aulas_concluidas INTEGER NOT NULL DEFAULT 0,
      total_aulas INTEGER NOT NULL DEFAULT 8, percentual INTEGER NOT NULL DEFAULT 0,
      atualizado_em TEXT NOT NULL)''');

    await _seed(db);
  }

  Future _seed(Database db) async {
    final now = DateTime.now().toIso8601String();
    for (final s in _sinaisSeed) await db.insert('sinais', {...s, 'criado_em': now});
    for (final p in _postsSeed) await db.insert('posts', {...p, 'criado_em': now});
    for (final v in _aulasSeed) await db.insert('videoaulas', {...v, 'criado_em': now});
    await db.insert('progresso', {
      'aulas_concluidas': 3, 'total_aulas': 8, 'percentual': 38,
      'atualizado_em': now,
    });
  }

  // ===== SINAIS CRUD =====
  Future<List<Sinal>> getAllSinais() async {
    final db = await database;
    return (await db.query('sinais', orderBy: 'categoria, palavra')).map(Sinal.fromMap).toList();
  }
  Future<List<Sinal>> getSinaisByCategoria(String cat) async {
    final db = await database;
    return (await db.query('sinais', where: 'categoria=?', whereArgs: [cat], orderBy: 'palavra')).map(Sinal.fromMap).toList();
  }
  Future<List<Sinal>> getFavoritos() async {
    final db = await database;
    return (await db.query('sinais', where: 'favorito=1', orderBy: 'palavra')).map(Sinal.fromMap).toList();
  }
  Future<List<Sinal>> searchSinais(String q) async {
    final db = await database;
    return (await db.query('sinais', where: 'palavra LIKE ? OR descricao LIKE ?', whereArgs: ['%$q%','%$q%'])).map(Sinal.fromMap).toList();
  }
  Future<int> insertSinal(Sinal s) async => (await database).insert('sinais', s.toMap());
  Future<int> updateSinal(Sinal s) async => (await database).update('sinais', s.toMap(), where: 'id=?', whereArgs: [s.id]);
  Future<int> toggleFavorito(int id, bool fav) async =>
      (await database).update('sinais', {'favorito': fav ? 1 : 0}, where: 'id=?', whereArgs: [id]);
  Future<int> deleteSinal(int id) async => (await database).delete('sinais', where: 'id=?', whereArgs: [id]);

  // ===== POSTS CRUD =====
  Future<List<PostComunidade>> getAllPosts() async {
    final db = await database;
    return (await db.query('posts', orderBy: 'id DESC')).map(PostComunidade.fromMap).toList();
  }
  Future<int> insertPost(PostComunidade p) async => (await database).insert('posts', p.toMap());
  Future<int> updatePost(PostComunidade p) async => (await database).update('posts', p.toMap(), where: 'id=?', whereArgs: [p.id]);
  Future<int> curtirPost(int id, int curtidas) async =>
      (await database).update('posts', {'curtidas': curtidas}, where: 'id=?', whereArgs: [id]);
  Future<int> deletePost(int id) async => (await database).delete('posts', where: 'id=?', whereArgs: [id]);

  // ===== VIDEOAULAS CRUD =====
  Future<List<Videoaula>> getAllVideoaulas() async {
    final db = await database;
    return (await db.query('videoaulas', orderBy: 'id')).map(Videoaula.fromMap).toList();
  }
  Future<int> insertVideoaula(Videoaula v) async => (await database).insert('videoaulas', v.toMap());
  Future<int> updateVideoaula(Videoaula v) async => (await database).update('videoaulas', v.toMap(), where: 'id=?', whereArgs: [v.id]);
  Future<int> deleteVideoaula(int id) async => (await database).delete('videoaulas', where: 'id=?', whereArgs: [id]);
  Future marcarConcluida(int id, bool val) async {
    await (await database).update('videoaulas', {'concluida': val ? 1 : 0}, where: 'id=?', whereArgs: [id]);
    await _atualizarProgresso();
  }

  // ===== PROGRESSO =====
  Future<Progresso?> getProgresso() async {
    final db = await database;
    final r = await db.query('progresso', limit: 1);
    return r.isEmpty ? null : Progresso.fromMap(r.first);
  }
  Future _atualizarProgresso() async {
    final db = await database;
    final total = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM videoaulas')) ?? 0;
    final done = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM videoaulas WHERE concluida=1')) ?? 0;
    final pct = total > 0 ? ((done / total) * 100).round() : 0;
    await db.update('progresso', {'aulas_concluidas': done, 'total_aulas': total, 'percentual': pct, 'atualizado_em': DateTime.now().toIso8601String()});
  }

  // ===== SEED DATA =====
  static const _sinaisSeed = [
    {'palavra':'Cachorro','descricao':'Como chamar um cachorro!','emoji':'🐶','categoria':'Animais','instrucao':'Bata na coxa com a mão aberta, como chamando um cão','favorito':0},
    {'palavra':'Gato','descricao':'Faça os bigodes do gatinho!','emoji':'🐱','categoria':'Animais','instrucao':'Puxe indicador e polegar das bochechas para os lados','favorito':0},
    {'palavra':'Pássaro','descricao':'Imite o bico do passarinho!','emoji':'🐦','categoria':'Animais','instrucao':'Junte indicador e polegar na frente da boca, abrindo e fechando','favorito':0},
    {'palavra':'Peixe','descricao':'Nadar nadar nadar!','emoji':'🐟','categoria':'Animais','instrucao':'Mão plana se movendo para frente em ondas','favorito':0},
    {'palavra':'Maçã','descricao':'Gire o punho na bochecha!','emoji':'🍎','categoria':'Frutas','instrucao':'Punho fechado com indicador tocando e girando na bochecha','favorito':0},
    {'palavra':'Banana','descricao':'Descasque a banana!','emoji':'🍌','categoria':'Frutas','instrucao':'Mão em L, movendo os dedos para baixo como descascando','favorito':0},
    {'palavra':'Uva','descricao':'Dedos em garra!','emoji':'🍇','categoria':'Frutas','instrucao':'Mão em garra descendo pelo antebraço oposto','favorito':0},
    {'palavra':'Laranja','descricao':'Esprema a laranja!','emoji':'🍊','categoria':'Frutas','instrucao':'Punho fechado abrindo e fechando na frente do queixo','favorito':0},
    {'palavra':'Vermelho','descricao':'Toque o lábio!','emoji':'🔴','categoria':'Cores','instrucao':'Indicador desce pelo lábio inferior','favorito':0},
    {'palavra':'Azul','descricao':'Mão em A e balança!','emoji':'🔵','categoria':'Cores','instrucao':'Mão em A balançando levemente no espaço neutro','favorito':0},
    {'palavra':'Verde','descricao':'V de verde!','emoji':'🟢','categoria':'Cores','instrucao':'Mão em V girando pelo pulso','favorito':0},
    {'palavra':'Amarelo','descricao':'A de amarelo!','emoji':'🟡','categoria':'Cores','instrucao':'Mão em A balançando lateralmente','favorito':0},
    {'palavra':'Um','descricao':'Dedo indicador levantado!','emoji':'1️⃣','categoria':'Números','instrucao':'Levante apenas o indicador da mão dominante','favorito':0},
    {'palavra':'Dois','descricao':'V de vitória!','emoji':'2️⃣','categoria':'Números','instrucao':'Indicador e médio levantados formando um V','favorito':0},
    {'palavra':'Três','descricao':'Três dedos!','emoji':'3️⃣','categoria':'Números','instrucao':'Polegar, indicador e médio levantados','favorito':0},
    {'palavra':'Quatro','descricao':'Quatro dedos!','emoji':'4️⃣','categoria':'Números','instrucao':'Todos os dedos levantados exceto o polegar','favorito':0},
    {'palavra':'Olá','descricao':'Mão aberta tocando a testa e abrindo','emoji':'👋','categoria':'Saudações','instrucao':'Mão aberta com palma voltada para frente, movendo para o lado','favorito':1},
    {'palavra':'Obrigado','descricao':'Mão toca o queixo e vai para frente','emoji':'🙏','categoria':'Saudações','instrucao':'Mão aberta toca queixo e avança levemente','favorito':1},
    {'palavra':'Amor','descricao':'Braços cruzados sobre o peito','emoji':'❤️','categoria':'Sentimentos','instrucao':'Cruze os braços sobre o peito em abraço','favorito':1},
    {'palavra':'Casa','descricao':'Pontas dos dedos formam telhado','emoji':'🏠','categoria':'Lugares','instrucao':'Pontas dos dedos se tocam formando triângulo (telhado)','favorito':0},
    {'palavra':'Água','descricao':'Letra W tocando o queixo','emoji':'💧','categoria':'Natureza','instrucao':'Mão em W toca o queixo duas vezes','favorito':0},
    {'palavra':'Amigo','descricao':'Indicadores se entrelaçam duas vezes','emoji':'🤝','categoria':'Pessoas','instrucao':'Indicadores curvados se entrelaçam e trocam de posição','favorito':0},
    {'palavra':'Feliz','descricao':'Mão aberta circula no peito','emoji':'😊','categoria':'Sentimentos','instrucao':'Mão plana faz círculos no peito no sentido horário','favorito':0},
    {'palavra':'Escola','descricao':'Bater palmas duas vezes','emoji':'🏫','categoria':'Lugares','instrucao':'Palmas se tocam duas vezes levemente','favorito':0},
  ];

  static const _postsSeed = [
    {'autor':'Ana Silva','avatar':'👩','conteudo':"Acabei de aprender o sinal de 'família'! 👨‍👩‍👧‍👦 Que lindo! Alguém mais está praticando?",'curtidas':12,'comentarios':3,'tempo':'2 min atrás'},
    {'autor':'Carlos Souza','avatar':'👨','conteudo':"Dica do dia: para o sinal de 'água' (💧), lembre-se de usar a letra W tocando no queixo. Pratiquei 20x hoje!",'curtidas':28,'comentarios':7,'tempo':'15 min atrás'},
    {'autor':'Maria Oliveira','avatar':'👩','conteudo':"Completei 40 aulas! 🎉 Cada dia me sinto mais próxima de me comunicar fluentemente em Libras. Não desistam!",'curtidas':54,'comentarios':14,'tempo':'1h atrás'},
    {'autor':'Pedro Lima','avatar':'👨','conteudo':"Minha filha surda ficou tão feliz quando me comuniquei com ela em Libras pela primeira vez. Esse app mudou nossa relação! ❤️",'curtidas':89,'comentarios':21,'tempo':'3h atrás'},
    {'autor':'Júlia Santos','avatar':'👩','conteudo':"Alguém tem dicas para memorizar o alfabeto em Libras mais rápido? Estou travando nas letras F e G!",'curtidas':6,'comentarios':15,'tempo':'5h atrás'},
  ];

  static const _aulasSeed = [
    {'titulo':'Introdução ao Alfabeto','duracao':'8 min','nivel':'Iniciante','emoji':'📝','estrelas':5,'concluida':1,'bloqueada':0},
    {'titulo':'Saudações Básicas','duracao':'12 min','nivel':'Iniciante','emoji':'👋','estrelas':5,'concluida':1,'bloqueada':0},
    {'titulo':'Números de 1 a 10','duracao':'10 min','nivel':'Iniciante','emoji':'🔢','estrelas':4,'concluida':1,'bloqueada':0},
    {'titulo':'Cores e Formas','duracao':'15 min','nivel':'Iniciante','emoji':'🎨','estrelas':0,'concluida':0,'bloqueada':0},
    {'titulo':'Família e Pessoas','duracao':'18 min','nivel':'Básico','emoji':'👨‍👩‍👧','estrelas':0,'concluida':0,'bloqueada':0},
    {'titulo':'Animais do Cotidiano','duracao':'14 min','nivel':'Básico','emoji':'🐾','estrelas':0,'concluida':0,'bloqueada':1},
    {'titulo':'Frases do Dia a Dia','duracao':'22 min','nivel':'Intermediário','emoji':'💬','estrelas':0,'concluida':0,'bloqueada':1},
    {'titulo':'Conversação Avançada','duracao':'30 min','nivel':'Intermediário','emoji':'🗣️','estrelas':0,'concluida':0,'bloqueada':1},
  ];
}
