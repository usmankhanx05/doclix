import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';

class UsersListScreen extends StatefulWidget {
  @override
  _UsersListScreenState createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AdminProvider>().fetchAllUsers());
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('All Users')),
      body: adminProvider.isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: adminProvider.users.length,
        itemBuilder: (ctx, i) {
          final user = adminProvider.users[i];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                child: user.avatarUrl == null ? Text(user.name[0]) : null,
              ),
              title: Text(user.name),
              subtitle: Text('${user.email} | Role: ${user.role}'),
              trailing: Switch(
                value: user.isBlocked,
                onChanged: (value) async {
                  await adminProvider.toggleBlockUser(user.id, user.isBlocked);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}