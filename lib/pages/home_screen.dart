// ignore_for_file: unused_import

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';
import 'add_note_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _kNotesKey = 'notes_v1';
  final List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // ---------- Persistence helpers ----------
  Note _noteFromJson(String s) {
    final m = jsonDecode(s) as Map<String, dynamic>;
    return Note(
      title: (m['title'] as String?) ?? '',
      content: (m['content'] as String?) ?? '',
      createdAt: DateTime.parse(m['createdAt'] as String),
    );
  }

  String _noteToJson(Note n) => jsonEncode({
        'title': n.title,
        'content': n.content,
        'createdAt': n.createdAt.toIso8601String(),
      });

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kNotesKey) ?? <String>[];
    setState(() {
      _notes
        ..clear()
        ..addAll(list.map(_noteFromJson));
    });
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kNotesKey, _notes.map(_noteToJson).toList());
  }
  // ------------------------------------------

  Future<void> _reload() async {
    await _loadNotes();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('รีเฟรชข้อมูลแล้ว')),
    );
  }

  // AlertDialog กลางจอ (หลังลบ)
  Future<void> _showAlertDialogLabel() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 48),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Center(
          child: Text(
            'AlertDialog',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final Widget list = _notes.isEmpty
        // หน้าว่าง: แสดง "AlertDialog" สีเทาและตัวบาง
        ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.32),
              Center(
                child: Text(
                  'AlertDialog',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],   // ✅ สีเทา
                        fontWeight: FontWeight.w300, // ✅ ตัวบาง
                      ),
                ),
              ),
            ],
          )
        : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: _notes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final note = _notes[index];
              return Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final result = await Navigator.push<Map<String, dynamic>?>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddNoteScreen(note: note, index: index),
                      ),
                    );
                    if (result == null) return;

                    if (result['delete'] == true && result['index'] != null) {
                      setState(() => _notes.removeAt(result['index'] as int));
                      await _saveNotes();

                      await _showAlertDialogLabel(); // แสดง AlertDialog หลังลบ

                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('ลบรายการแล้ว')),
                      );
                    } else if (result['note'] != null &&
                        result['index'] != null) {
                      setState(() =>
                          _notes[result['index'] as int] = result['note'] as Note);
                      await _saveNotes();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('บันทึกการแก้ไขแล้ว')),
                      );
                    }
                  },
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DateBadge(date: note.createdAt, color: cs.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      note.title.isEmpty
                                          ? '(ไม่มีชื่อเรื่อง)'
                                          : note.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    DateFormat.jm().format(note.createdAt),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                note.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Diary'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'รีเฟรช',
            onPressed: _reload,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: list,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<Map<String, dynamic>?>(
            context,
            MaterialPageRoute(builder: (_) => const AddNoteScreen()),
          );
          if (result == null) return;

          if (result['note'] != null && result['index'] == null) {
            setState(() => _notes.insert(0, result['note'] as Note));
            await _saveNotes();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('บันทึกโน้ตเรียบร้อย')),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: const Text(''),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date, required this.color});
  final DateTime date;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final d = DateFormat('dd').format(date);
    final m = DateFormat.MMM().format(date).toUpperCase();
    final y = DateFormat('yyyy').format(date);

    return Container(
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            m,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.0,
              letterSpacing: .5,
            ),
          ),
          Text(
            d,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
          ),
          Text(
            y,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
