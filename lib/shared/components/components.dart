import 'package:flutter/material.dart';
import 'package:to_do/shared/cubit/cubit.dart';

Widget defultFormfiled({
  required TextEditingController controller,
  required Function validate,
  required TextInputType type,
  required String label,
  required IconData prefixicon,
  bool obscure = false,
  IconData? suffix,
  VoidCallback? sufiixpressed,
  VoidCallback? ontap,
}) {
  return TextFormField(
    controller: controller,
    onTap: ontap,
    validator: (value) => validate(value),
    obscureText: obscure,
    keyboardType: type,
    decoration: InputDecoration(
      labelText: label,
      border: OutlineInputBorder(),
      prefixIcon: Icon(
        prefixicon,
      ),
      suffix: suffix != null
          ? IconButton(
              onPressed: sufiixpressed,
              icon: Icon(suffix),
              iconSize: 20,
            )
          : null,
    ),
  );
}

Widget itembuldertask(Map model, context) => Dismissible(
      key: Key(model['id'].toString()),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              child: Text(
                '${model['time']}',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
              backgroundColor: Colors.deepPurple,
            ),
            SizedBox(
              width: 20,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${model['name']}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${model['date']}',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 10,
            ),
            IconButton(
              onPressed: () {
                AppCubit.get(context).updatedata(
                  status: 'done',
                  id: model['id'],
                );
              },
              icon: Icon(
                Icons.check_box,
                color: Colors.green,
              ),
            ),
            IconButton(
              onPressed: () {
                AppCubit.get(context).updatedata(
                  status: 'archived',
                  id: model['id'],
                );
              },
              icon: Icon(
                Icons.archive,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (direction) {
        AppCubit.get(context).deletedata(
          id: model['id'],
        );
      },
    );
