import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';
import 'package:to_do/modules/archived/archived.dart';
import 'package:to_do/modules/done_task/done_task.dart';
import 'package:to_do/modules/new_task/new_task.dart';
import 'package:to_do/shared/cubit/states.dart';

class AppCubit extends Cubit<AppStates> {
  AppCubit() : super(AppInitialState());

  static AppCubit get(context) => BlocProvider.of(context);
  int currentIndex = 0;
  bool isShowBottomSheet = false;
  IconData bottomIcon = Icons.edit;
  List<Widget> screens = [
    NewTask(),
    Donetske(),
    Archived(),
  ];
  var dataBase;

  List<String> titles = [
    'New Tasks',
    'Done Tasks',
    'Archived Tasks',
  ];

  void changeIndex(int index) {
    currentIndex = index;
    emit(AppChangeBottomNaveState());
  }

  List<Map> newtasks = [];
  List<Map> donetasks = [];
  List<Map> archivedtasks = [];
  void creatDatabase() {
    openDatabase(
      'todo',
      version: 1,
      onCreate: (database, version) {
        print('Data Base created');
        database
            .execute(
                'CREATE TABLE task(id INTEGER PRIMARY KEY,name TEXT,date TEXT,time TEXT,status TEXT)')
            .then((value) => null)
            .catchError((error) {
          print('Error on created Table');
        });
      },
      onOpen: (database) {
        getDateFromDatebase(database);
        print('Data Base opened');
      },
    ).then((value) {
      dataBase = value;

      emit(AppGetDatabaseState());
    });
  }

  inserttoDatebase({
    required String title,
    required String time,
    required String date,
  }) async {
    await dataBase.transaction((txn) {
      txn
          .rawInsert(
              'INSERT INTO task(name ,date ,time , status) VALUES("$title","$date","$time","new")')
          .then((value) {
        print('$value Insert to data base');
        emit(AppInsertDatabaseState());
        getDateFromDatebase(dataBase);
      }).catchError((error) {
        print('Error when Insert record ${error.toString()}');
      });
      return Future(() => null);
    });
  }

  void updatedata({
    required String status,
    required int id,
  }) async {
    dataBase.rawUpdate(
      'UPDATE task SET status = ?  WHERE id = ?',
      ['$status', id],
    ).then((value) {
      getDateFromDatebase(dataBase);
      emit(AppUpdateDatabaseState());
    });
  }

  void getDateFromDatebase(Database database) {
    newtasks = [];
    donetasks = [];
    archivedtasks = [];
    emit(AppGetDatabaseState());
    database.rawQuery('SELECT * FROM task').then((value) {
      value.forEach((element) {
        if (element['status'] == 'new')
          newtasks.add(element);
        else if (element['status'] == 'done')
          donetasks.add(element);
        else if (element['status'] == 'archived') archivedtasks.add(element);
      });
      emit(AppGetDatabaseState());
    });
  }

  void changeBottomSheatState({
    required bool ishow,
    required IconData icon,
  }) {
    isShowBottomSheet = ishow;
    bottomIcon = icon;
    emit(AppChangeBottomSheatState());
  }

  void deletedata({
    required int id,
  }) async {
    dataBase.rawDelete('DELETE FROM task WHERE id = ?', [id]).then((value) {
      getDateFromDatebase(dataBase);
      emit(AppDeleteDatabaseState());
    });
  }
}
