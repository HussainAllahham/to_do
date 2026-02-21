import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:to_do/shared/components/components.dart';
import 'package:to_do/shared/cubit/cubit.dart';
import 'package:to_do/shared/cubit/states.dart';

var scaffoldKey = GlobalKey<ScaffoldState>();

var titleControler = TextEditingController();
var timeControler = TextEditingController();
var dateControler = TextEditingController();

var formKey = GlobalKey<FormState>();

// ignore: must_be_immutable
class Home_screen extends StatelessWidget {
  late Database dataBase;

  Home_screen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (BuildContext context) => AppCubit()..creatDatabase(),
      child: BlocConsumer<AppCubit, AppStates>(
        listener: (context, state) {
          if (state is AppInsertDatabaseState) {
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          return Scaffold(
            key: scaffoldKey,
            appBar: AppBar(
              centerTitle: true,
              title: Text(
                AppCubit.get(context)
                    .titles[AppCubit.get(context).currentIndex],
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.greenAccent,
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                if (AppCubit.get(context).isShowBottomSheet) {
                  if (formKey.currentState!.validate()) {
                    AppCubit.get(context).inserttoDatebase(
                        title: titleControler.text,
                        time: timeControler.text,
                        date: dateControler.text);
                  }
                } else {
                  scaffoldKey.currentState
                      ?.showBottomSheet(
                        (context) => Container(
                          color: Colors.grey[200],
                          padding: EdgeInsets.all(20.0),
                          child: Form(
                            key: formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                defultFormfiled(
                                  controller: titleControler,
                                  validate: (String value) {
                                    if (value.isEmpty) {
                                      return 'title must be not empty';
                                    }
                                    return null;
                                  },
                                  type: TextInputType.text,
                                  label: 'Title',
                                  prefixicon: Icons.title_outlined,
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                defultFormfiled(
                                  controller: timeControler,
                                  validate: (String value) {
                                    if (value.isEmpty) {
                                      return 'Time must be not empty';
                                    }
                                    return null;
                                  },
                                  ontap: () {
                                    showTimePicker(
                                      context: context,
                                      initialTime: TimeOfDay.now(),
                                    ).then((value) => (
                                          timeControler.text =
                                              value!.format(context).toString(),
                                        ));
                                  },
                                  type: TextInputType.datetime,
                                  label: 'Time',
                                  prefixicon: Icons.watch_later_rounded,
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                defultFormfiled(
                                  controller: dateControler,
                                  validate: (String value) {
                                    if (value.isEmpty) {
                                      return 'Date must be not empty';
                                    }
                                    return null;
                                  },
                                  ontap: () {
                                    showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime.parse('2024-03-10'),
                                    ).then(
                                      (value) => (
                                        dateControler.text =
                                            DateFormat.yMMMEd().format(value!),
                                      ),
                                    );
                                  },
                                  type: TextInputType.datetime,
                                  label: 'Date',
                                  prefixicon: Icons.calendar_month_outlined,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .closed
                      .then((value) {
                    AppCubit.get(context).changeBottomSheatState(
                      ishow: false,
                      icon: Icons.edit,
                    );
                  });
                  AppCubit.get(context).changeBottomSheatState(
                    ishow: true,
                    icon: Icons.add,
                  );
                }
              },
              child: Icon(AppCubit.get(context).bottomIcon),
              backgroundColor: Colors.greenAccent,
            ),
            body: AppCubit.get(context)
                .screens[AppCubit.get(context).currentIndex],
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: AppCubit.get(context).currentIndex,
              onTap: (index) {
                AppCubit.get(context).changeIndex(index);
              },
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.menu),
                  label: 'New Task',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.check_box),
                  label: 'Done',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.archive_outlined),
                  label: 'Archived',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
