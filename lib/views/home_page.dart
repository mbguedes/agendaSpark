import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../core/app_colors.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = FirebaseAuth.instance.currentUser;
  String? selectedTeamId;
  String selectedTeamName = "Selecionar Equipe";
  String? userRole;

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // --- FUNÇÕES DE LÓGICA ---

  Future<void> _showCreateTeamDialog() async {
    final controller = TextEditingController();
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nova Equipe'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Nome da equipe"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                String safeEmail = user!.email!.replaceAll('.', '_');
                await FirebaseFirestore.instance.collection('teams').add({
                  'name': controller.text,
                  'createdBy': user?.uid,
                  'members': [user?.email],
                  'roles': {safeEmail: 'Editor'},
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Criar'),
          ),
        ],
      ),
    );
  }

  // NOVA LÓGICA: Convite apenas para quem já logou no APK
  Future<void> _showInviteUserDialog() async {
    if (selectedTeamId == null || userRole != 'Editor') return;

    final emailController = TextEditingController();
    String inviteRole = 'Padrão';

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Adicionar à Equipe'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "O usuário precisa ter logado no app uma vez.",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(hintText: "E-mail do usuário"),
              ),
              const SizedBox(height: 10),
              DropdownButton<String>(
                value: inviteRole,
                isExpanded: true,
                items: ['Padrão', 'Editor'].map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
                onChanged: (val) => setDialogState(() => inviteRole = val!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                String emailInput = emailController.text.trim();

                // Valida se o usuário existe no nosso banco
                var userDoc = await FirebaseFirestore.instance
                    .collection('users')
                    .doc(emailInput)
                    .get();

                if (userDoc.exists) {
                  String safeEmail = emailInput.replaceAll('.', '_');
                  await FirebaseFirestore.instance.collection('teams').doc(selectedTeamId).update({
                    'members': FieldValue.arrayUnion([emailInput]),
                    'roles.$safeEmail': inviteRole,
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Usuário adicionado!")),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("E-mail não encontrado no sistema.")),
                  );
                }
              },
              child: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateAppointmentDialog() async {
    if (selectedTeamId == null || userRole != 'Editor') return;

    final titleController = TextEditingController();
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Novo Agendamento'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(hintText: "Título do compromisso"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty) {
                DateTime dateToSave = _selectedDay ?? _focusedDay;
                DateTime pureDate = DateTime(dateToSave.year, dateToSave.month, dateToSave.day);

                await FirebaseFirestore.instance.collection('appointments').add({
                  'teamId': selectedTeamId,
                  'title': titleController.text,
                  'date': Timestamp.fromDate(pureDate),
                  'createdBy': user?.email,
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Agendar'),
          ),
        ],
      ),
    );
  }

  void _showTeamSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      builder: (context) => StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('teams')
            .where('members', arrayContains: user?.email)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final teams = snapshot.data!.docs;

          return ListView.builder(
            itemCount: teams.length,
            itemBuilder: (context, index) {
              final team = teams[index];
              final roles = team['roles'] as Map<String, dynamic>;
              final myRole = roles[user?.email?.replaceAll('.', '_')] ?? 'Padrão';

              return ListTile(
                title: Text(team['name'], style: const TextStyle(color: Colors.white)),
                subtitle: Text("Seu cargo: $myRole", style: const TextStyle(color: Colors.white54)),
                onTap: () {
                  setState(() {
                    selectedTeamId = team.id;
                    selectedTeamName = team['name'];
                    userRole = myRole;
                  });
                  Navigator.pop(context);
                },
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: GestureDetector(
          onTap: _showTeamSelector,
          child: Row(
            children: [
              Expanded(child: Text(selectedTeamName, overflow: TextOverflow.ellipsis)),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
        actions: [
          if (userRole == 'Editor')
            IconButton(icon: const Icon(Icons.person_add_alt_1), onPressed: _showInviteUserDialog),
          IconButton(icon: const Icon(Icons.group_add), onPressed: _showCreateTeamDialog),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) async {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });

              if (selectedTeamId != null) {
                final startOfDay = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
                final query = await FirebaseFirestore.instance
                    .collection('appointments')
                    .where('teamId', isEqualTo: selectedTeamId)
                    .where('date', isEqualTo: Timestamp.fromDate(startOfDay))
                    .get();

                if (query.docs.isNotEmpty && mounted) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppColors.primary,
                      title: Text("Compromissos - ${selectedDay.day}/${selectedDay.month}", style: const TextStyle(color: Colors.white)),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: query.docs.map((doc) => ListTile(
                          title: Text(doc['title'], style: const TextStyle(color: Colors.white)),
                          leading: const Icon(Icons.check_circle, color: Colors.orange),
                        )).toList(),
                      ),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Fechar", style: TextStyle(color: Colors.white)))],
                    ),
                  );
                }
              }
            },
            onFormatChanged: (format) => setState(() => _calendarFormat = format),
            calendarStyle: CalendarStyle(
              defaultTextStyle: const TextStyle(color: Colors.white),
              weekendTextStyle: const TextStyle(color: Colors.redAccent),
              outsideDaysVisible: false,
              todayDecoration: BoxDecoration(color: AppColors.primary.withOpacity(0.5), shape: BoxShape.circle),
              selectedDecoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(color: Colors.white, fontSize: 17),
              leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
              rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
            ),
          ),
          const Divider(color: Colors.white24),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text("Próximos compromissos do mês", style: TextStyle(color: Colors.orange.shade300, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: selectedTeamId == null
                ? const Center(child: Text("Selecione uma equipe", style: TextStyle(color: Colors.white54)))
                : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('appointments')
                  .where('teamId', isEqualTo: selectedTeamId)
                  .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)))
                  .orderBy('date', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("Erro: ${snapshot.error}"));
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text("Nenhum compromisso futuro.", style: TextStyle(color: Colors.white54)));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final DateTime date = (data['date'] as Timestamp).toDate();
                    return ListTile(
                      leading: CircleAvatar(backgroundColor: Colors.orange, child: Text(date.day.toString(), style: const TextStyle(color: Colors.white))),
                      title: Text(data['title'], style: const TextStyle(color: Colors.white)),
                      subtitle: Text("Dia ${date.day}/${date.month} - Por: ${data['createdBy']}", style: const TextStyle(color: Colors.white70)),
                      trailing: userRole == 'Editor' ? IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => docs[index].reference.delete()) : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: (selectedTeamId != null && userRole == 'Editor')
          ? FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: _showCreateAppointmentDialog,
        child: const Icon(Icons.add_alarm),
      )
          : null,
    );
  }
}