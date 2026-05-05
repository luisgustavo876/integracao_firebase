import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:integracao_firebase/widgets/messageCard.dart';
import 'package:integracao_firebase/widgets/widgetsInput.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'models/mensagens.dart';
import 'widgets/widgetsButton.dart';
import 'widgets/widgetsTexto.dart';
class MensagensFirestore extends StatefulWidget {
String user;
String friend;
MensagensFirestore(this.user, this.friend);

  @override
  _MensagensFirestoreState createState() => _MensagensFirestoreState();
}

class _MensagensFirestoreState extends State<MensagensFirestore> {
  final _friend= TextEditingController();
  final _user = TextEditingController();
  final _msg = TextEditingController();
  final _qtdmsg = TextEditingController();
   List _resultsList = [];
   late QuerySnapshot result;

  Future<void> inicializarFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    Firebase.initializeApp().whenComplete(() => print("Conectado no Firebase"));
  }



  Future<void> _buscaRegistro() async {
    var banco = FirebaseFirestore.instance.collection("msg");
    var filtroColecao = banco;
    var consulta;
    consulta = filtroColecao
        .where("friend", isEqualTo: _friend.text.trim())
        .where("user", isEqualTo: _user.text.trim())
        .limit(100);
    result = await consulta.get();
    setState(() {
      _resultsList = result.docs;
    });
  }

  Widget ContainerOldMessages() {
    return Container(
      color: Colors.transparent,
      height: 270,
      width: double.maxFinite,
      margin: EdgeInsets.only(left: 3, right: 3, bottom: 0, top: 0),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _resultsList.length,
        itemBuilder: (BuildContext ctx, int index) =>
            buildMessageCard(ctx, _resultsList[index], widget.friend),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    inicializarFirebase();
    _user.text=widget.user.toString();
    _friend.text=widget.friend.toString();
    return Scaffold(
      appBar: AppBar(
        title: Text("Mensagens"),

      ),
      body: _body(),
    );
  }
  _body(){
    return ListView(
    padding: EdgeInsets.all(9),
    children: [
      Textos("Conversas com seu amigo: "+ _friend.text ),
      Textos(" ",),
      ContainerOldMessages(),
      InputTextos("","Digite a mensagem:",controller: _msg),
      Botoes("Enviar", onPressed:() {
        _clicksend(context);
          }
        ),
      Botoes("Receber", onPressed: _buscaRegistro)
    ],
    );


  }



  ContainerInsere(TextEditingController txt, String label, String rotulo)
  {
    return Container(
      color: Colors.transparent,
      margin: EdgeInsets.only(left: 3, right: 3, bottom: 0, top: 0),
      child: InputTextos(rotulo, label,controller: txt,),
      alignment: AlignmentDirectional.topStart,
    );
  }


  void _clicksend(BuildContext ctx) {
    Mensagens ms = new Mensagens();
    ms.friend = _friend.text.toString().trim();
    ms.user = _user.text.toString().trim();
    ms.msg = _msg.text.toString().trim();
    ms.dt = DateTime.now();

    CollectionReference instanciaColecaoFirestore = FirebaseFirestore.instance.collection("msg");

    Future<void> addMsg() {
      return instanciaColecaoFirestore
          .doc(ms.dt.toString().trim())
          .set(ms.toJson())
          .then((value) => print("Mensagem adicionada"))
          .catchError((onError) => print("Erro ao gravar no banco $onError"));
    }

    addMsg();
  }


}

