import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';

// ---------------- Storage ----------------
class ProfileStore {
  static Map<String, dynamic> defaults() => {
        'name': '',
        'country': 'Bangladesh',
        'timezone': 'GMT+6 (Dhaka)',
        'language': 'Bangla',
        'bed': '23:00',
        'wake': '06:00',
        'weekendDiff': false,
        'wBed': '00:00',
        'wWake': '08:00',
        'schoolDays': [7, 1, 2, 3, 4],
        'schoolStart': '08:00',
        'schoolEnd': '14:00',
        'holidays': [],
        'subjects': [],
        'exams': [],
        'breakfast': '07:30',
        'lunch': '14:30',
        'dinner': '20:00',
        'activities': [],
        'garden': false,
        'gardenEvery': 3,
        'gardenMin': 45,
        'gardenLong': true,
        'gardenLongHours': 2.5,
        'step': 0,
        'done': false,
      };

  static Future<Map<String, dynamic>> load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString('profile');
    if (s == null) return defaults();
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return {...defaults(), ...m};
    } catch (_) {
      return defaults();
    }
  }

  static Future<void> save(Map<String, dynamic> m) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('profile', jsonEncode(m));
  }
}

// ---------------- Helpers ----------------
String _hm(String s) {
  final p = s.split(':');
  final h = int.parse(p[0]);
  final ap = h >= 12 ? 'PM' : 'AM';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${p[1]} $ap';
}

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _n(num v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

InputDecoration _dec(String l) => InputDecoration(
      labelText: l,
      filled: true,
      fillColor: kCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );

// ---------------- Dashboard card ----------------
class SetupCard extends StatefulWidget {
  const SetupCard({super.key});
  @override
  State<SetupCard> createState() => _SetupCardState();
}

class _SetupCardState extends State<SetupCard> {
  Map<String, dynamic>? _p;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await ProfileStore.load();
    if (mounted) setState(() => _p = p);
  }

  Future<void> _open() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SetupWizard()));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    if (p == null) return const SizedBox.shrink();
    final done = p['done'] == true;
    final started =
        (p['name'] as String).isNotEmpty || ((p['step'] as int?) ?? 0) > 0;
    final subjects = (p['subjects'] as List).length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(done ? "Today's Routine" : 'Set up your profile',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            done
                ? 'Routine generation comes in Phase 6. Your profile is saved: ${(p['name'] as String).isEmpty ? 'Guest' : p['name']}, $subjects subject(s).'
                : 'Tell SMART LIFE about your sleep, school, study and garden so it can build your routine.',
            style: const TextStyle(color: kMuted),
          ),
          const SizedBox(height: 12),
          done
              ? OutlinedButton.icon(
                  onPressed: _open,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit My Information'))
              : FilledButton(
                  onPressed: _open,
                  child: Text(started ? 'Continue setup' : 'Start setup')),
        ],
      ),
    );
  }
}

// ---------------- Wizard ----------------
class SetupWizard extends StatefulWidget {
  const SetupWizard({super.key});
  @override
  State<SetupWizard> createState() => _SetupWizardState();
}

class _SetupWizardState extends State<SetupWizard> {
  Map<String, dynamic>? _p;
  int _step = 0;

  static const _titles = [
    'Personal Information',
    'Sleep Schedule',
    'School Schedule',
    'Study Profile',
    'Daily Lifestyle',
    'Garden & Activities',
    'Review',
  ];
  static const _dayNames = {
    1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat', 7: 'Sun'
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await ProfileStore.load();
    if (!mounted) return;
    var s = (p['step'] as int?) ?? 0;
    if (p['done'] == true || s < 0) s = 0;
    if (s > 6) s = 6;
    setState(() {
      _p = p;
      _step = s;
    });
  }

  Future<void> _save({bool finish = false}) async {
    final p = _p!;
    p['step'] = _step;
    if (finish) p['done'] = true;
    await ProfileStore.save(p);
  }

  Future<void> _exit() async {
    await _save();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _next() async {
    if (_step < 6) {
      setState(() => _step++);
      await _save();
    } else {
      await _save(finish: true);
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _back() {
    setState(() => _step--);
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _exit();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: kBg,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back), onPressed: _exit),
          title: Text('Step ${_step + 1}/7 • ${_titles[_step]}',
              style: const TextStyle(fontSize: 16)),
          actions: [
            TextButton(onPressed: _exit, child: const Text('Save & exit'))
          ],
        ),
        body: p == null
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      value: (_step + 1) / 7,
                      minHeight: 3,
                      backgroundColor: kCard,
                      color: kCyan,
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: _body(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                      child: Row(
                        children: [
                          if (_step > 0)
                            Expanded(
                                child: OutlinedButton(
                                    onPressed: _back,
                                    child: const Text('Back'))),
                          if (_step > 0) const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: _next,
                              child: Text(_step == 6 ? 'Save' : 'Next'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  List<Widget> _body() {
    switch (_step) {
      case 0:
        return _s0();
      case 1:
        return _s1();
      case 2:
        return _s2();
      case 3:
        return _s3();
      case 4:
        return _s4();
      case 5:
        return _s5();
      default:
        return _s6();
    }
  }

  // ----- small widgets -----
  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text(t,
            style: const TextStyle(fontWeight: FontWeight.w700, color: kCyan)),
      );

  Widget _note(IconData i, String t) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(i, color: kPurple, size: 20),
            const SizedBox(width: 10),
            Expanded(
                child: Text(t,
                    style: const TextStyle(color: kMuted, fontSize: 13))),
          ],
        ),
      );

  Widget _text(String label, String key) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          key: ValueKey('f_$key'),
          initialValue: '${_p![key] ?? ''}',
          decoration: _dec(label),
          onChanged: (v) => _p![key] = v,
        ),
      );

  Widget _time(String label, String key) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(_hm(_p![key] as String),
              style: const TextStyle(
                  color: kCyan, fontWeight: FontWeight.w700)),
        ),
        onTap: () => _pickTime(key),
      );

  Future<void> _pickTime(String key) async {
    final parts = (_p![key] as String).split(':');
    final t = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
    );
    if (t != null) {
      setState(() => _p![key] =
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
    }
  }

  Widget _chips(List<String> opts, String cur, void Function(String) onSel) =>
      Wrap(
        spacing: 8,
        children: [
          for (final o in opts)
            ChoiceChip(
                label: Text(o),
                selected: cur == o,
                onSelected: (_) => onSel(o)),
        ],
      );

  Widget _stepper(
      String label, String key, num step, num min, num max, String unit) {
    final v = _p![key] as num;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text('${_n(v)} $unit', style: const TextStyle(color: kCyan)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed:
                v - step >= min ? () => setState(() => _p![key] = v - step) : null,
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed:
                v + step <= max ? () => setState(() => _p![key] = v + step) : null,
          ),
        ],
      ),
    );
  }

  Future<String?> _askText(String title, String hint) async {
    final c = TextEditingController();
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
            controller: c, autofocus: true, decoration: _dec(hint)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Add')),
        ],
      ),
    );
    return (r == null || r.isEmpty) ? null : r;
  }

  // ----- Step 0: personal -----
  List<Widget> _s0() => [
        _note(Icons.auto_awesome,
            'AI Chat Setup will be available after the AI assistant is connected (Phase 9). For now, use the forms. All fields are optional.'),
        _text('Name or preferred name', 'name'),
        _text('Country', 'country'),
        _text('Timezone', 'timezone'),
        _label('Preferred language'),
        _chips(['Bangla', 'English'], _p!['language'] as String,
            (v) => setState(() => _p!['language'] = v)),
      ];

  // ----- Step 1: sleep -----
  List<Widget> _s1() => [
        _time('Usual bedtime', 'bed'),
        _time('Wake-up time', 'wake'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Different weekend schedule'),
          value: _p!['weekendDiff'] == true,
          onChanged: (v) => setState(() => _p!['weekendDiff'] = v),
        ),
        if (_p!['weekendDiff'] == true) ...[
          _time('Weekend bedtime', 'wBed'),
          _time('Weekend wake-up', 'wWake'),
        ],
      ];

  // ----- Step 2: school -----
  List<Widget> _s2() {
    final days = _p!['schoolDays'] as List;
    final holidays = _p!['holidays'] as List;
    return [
      _label('School days'),
      Wrap(
        spacing: 8,
        children: [
          for (final d in [1, 2, 3, 4, 5, 6, 7])
            FilterChip(
              label: Text(_dayNames[d]!),
              selected: days.contains(d),
              onSelected: (v) => setState(() {
                if (v) {
                  days.add(d);
                } else {
                  days.remove(d);
                }
              }),
            ),
        ],
      ),
      const SizedBox(height: 6),
      const Text('Unselected days are weekly holidays (default: Fri & Sat).',
          style: TextStyle(color: kMuted, fontSize: 12)),
      const SizedBox(height: 10),
      _time('School starts', 'schoolStart'),
      _time('School finishes', 'schoolEnd'),
      _label('Special school holidays'),
      if (holidays.isEmpty)
        const Text('No special holidays added.',
            style: TextStyle(color: kMuted)),
      Wrap(
        spacing: 8,
        children: [
          for (final h in holidays)
            Chip(
              label: Text('$h'),
              onDeleted: () => setState(() => holidays.remove(h)),
            ),
        ],
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _addHoliday,
        icon: const Icon(Icons.event),
        label: const Text('Add holiday date'),
      ),
    ];
  }

  Future<void> _addHoliday() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (d == null) return;
    final s = _ymd(d);
    final list = _p!['holidays'] as List;
    if (!list.contains(s)) {
      setState(() {
        list.add(s);
        list.sort();
      });
    }
  }

  // ----- Step 3: study -----
  List<Widget> _s3() {
    final subjects = _p!['subjects'] as List;
    final exams = _p!['exams'] as List;
    return [
      _label('Subjects'),
      if (subjects.isEmpty)
        const Text('No subjects yet.', style: TextStyle(color: kMuted)),
      for (int i = 0; i < subjects.length; i++) _subjectTile(i, subjects),
      OutlinedButton.icon(
        onPressed: () => _subjectDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add subject'),
      ),
      _label('Upcoming exams'),
      if (exams.isEmpty)
        const Text('No exams added.', style: TextStyle(color: kMuted)),
      for (int i = 0; i < exams.length; i++)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('${(exams[i] as Map)['name']}'),
          subtitle: Text('${(exams[i] as Map)['date']}',
              style: const TextStyle(color: kMuted)),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => setState(() => exams.removeAt(i)),
          ),
        ),
      OutlinedButton.icon(
        onPressed: _examDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add exam'),
      ),
    ];
  }

  Widget _subjectTile(int i, List subjects) {
    final s = subjects[i] as Map;
    return Card(
      color: kCard,
      child: ListTile(
        onTap: () => _subjectDialog(i),
        title: Text('${s['name']}'),
        subtitle: Text(
            'Chapters ${s['done']}/${s['total']} • ${s['level']} • Priority: ${s['priority']}',
            style: const TextStyle(color: kMuted, fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () => setState(() => subjects.removeAt(i)),
        ),
      ),
    );
  }

  Future<void> _subjectDialog([int? index]) async {
    final list = _p!['subjects'] as List;
    final cur = index == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(list[index] as Map);
    final name = TextEditingController(text: '${cur['name'] ?? ''}');
    final total = TextEditingController(text: '${cur['total'] ?? ''}');
    final done = TextEditingController(text: '${cur['done'] ?? ''}');
    String level = (cur['level'] as String?) ?? 'Medium';
    String prio = (cur['priority'] as String?) ?? 'Medium';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(index == null ? 'Add subject' : 'Edit subject'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: name, decoration: _dec('Subject name')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: TextField(
                          controller: total,
                          keyboardType: TextInputType.number,
                          decoration: _dec('Total chapters'))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: TextField(
                          controller: done,
                          keyboardType: TextInputType.number,
                          decoration: _dec('Completed'))),
                ]),
                const SizedBox(height: 12),
                const Text('Strength'),
                const SizedBox(height: 6),
                _chips(['Weak', 'Medium', 'Strong'], level,
                    (v) => setD(() => level = v)),
                const SizedBox(height: 12),
                const Text('Priority'),
                const SizedBox(height: 6),
                _chips(['High', 'Medium', 'Low'], prio,
                    (v) => setD(() => prio = v)),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    final t = int.tryParse(total.text) ?? 0;
    var d = int.tryParse(done.text) ?? 0;
    if (d > t) d = t;
    final item = {
      'name': name.text.trim(),
      'total': t,
      'done': d,
      'level': level,
      'priority': prio,
    };
    setState(() {
      if (index == null) {
        list.add(item);
      } else {
        list[index] = item;
      }
    });
  }

  Future<void> _examDialog() async {
    final name = TextEditingController();
    DateTime? date;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Add exam'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: name,
                  decoration: _dec('Exam / subject name')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(date == null ? 'Pick date' : _ymd(date!)),
                onPressed: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: now,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 3),
                  );
                  if (d != null) setD(() => date = d);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    setState(() => (_p!['exams'] as List).add({
          'name': name.text.trim(),
          'date': date == null ? '' : _ymd(date!),
        }));
  }

  // ----- Step 4: lifestyle -----
  List<Widget> _s4() {
    final acts = _p!['activities'] as List;
    return [
      _label('Meal times'),
      _time('Breakfast', 'breakfast'),
      _time('Lunch', 'lunch'),
      _time('Dinner', 'dinner'),
      _label('Rest, recreation & regular responsibilities'),
      if (acts.isEmpty)
        const Text('Nothing added yet (optional).',
            style: TextStyle(color: kMuted)),
      Wrap(
        spacing: 8,
        children: [
          for (final a in acts)
            Chip(
              label: Text('$a'),
              onDeleted: () => setState(() => acts.remove(a)),
            ),
        ],
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () async {
          final t = await _askText('Add activity', 'e.g. Evening walk');
          if (t != null) setState(() => acts.add(t));
        },
        icon: const Icon(Icons.add),
        label: const Text('Add activity'),
      ),
    ];
  }

  // ----- Step 5: garden -----
  List<Widget> _s5() => [
        _note(Icons.local_florist,
            'Garden activities are optional and are never scheduled every day.'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('I have a garden'),
          value: _p!['garden'] == true,
          onChanged: (v) => setState(() => _p!['garden'] = v),
        ),
        if (_p!['garden'] == true) ...[
          _stepper('Visit every', 'gardenEvery', 1, 1, 14, 'days'),
          _stepper('Regular visit length', 'gardenMin', 15, 15, 180, 'minutes'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('One longer weekly session'),
            value: _p!['gardenLong'] == true,
            onChanged: (v) => setState(() => _p!['gardenLong'] = v),
          ),
          if (_p!['gardenLong'] == true)
            _stepper('Long session length', 'gardenLongHours', 0.5, 1, 5,
                'hours'),
        ],
      ];

  // ----- Step 6: review -----
  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 110,
                child: Text(k, style: const TextStyle(color: kMuted))),
            Expanded(child: Text(v)),
          ],
        ),
      );

  List<Widget> _s6() {
    final p = _p!;
    final days = (p['schoolDays'] as List).cast<int>().toList()..sort();
    final subjects = p['subjects'] as List;
    final name = (p['name'] as String).trim();
    return [
      _note(Icons.info_outline,
          'Tap Save to store this on your phone. The AI routine preview will be added in Phase 6 when the routine engine is built.'),
      _kv('Name', name.isEmpty ? '—' : name),
      _kv('Country', '${p['country']} • ${p['timezone']}'),
      _kv('Language', '${p['language']}'),
      _kv('Sleep', '${_hm(p['bed'])} → ${_hm(p['wake'])}'),
      if (p['weekendDiff'] == true)
        _kv('Weekend sleep', '${_hm(p['wBed'])} → ${_hm(p['wWake'])}'),
      _kv('School days', days.map((d) => _dayNames[d]).join(', ')),
      _kv('School hours', '${_hm(p['schoolStart'])} → ${_hm(p['schoolEnd'])}'),
      _kv('Holidays', '${(p['holidays'] as List).length} added'),
      _kv(
          'Subjects',
          subjects.isEmpty
              ? '—'
              : subjects.map((s) => '${(s as Map)['name']}').join(', ')),
      _kv('Exams', '${(p['exams'] as List).length} added'),
      _kv('Meals',
          '${_hm(p['breakfast'])}, ${_hm(p['lunch'])}, ${_hm(p['dinner'])}'),
      _kv('Activities', '${(p['activities'] as List).length} added'),
      _kv(
          'Garden',
          p['garden'] == true
              ? 'Every ${p['gardenEvery']} days, ${p['gardenMin']} min'
                  '${p['gardenLong'] == true ? ', weekly ${_n(p['gardenLongHours'] as num)} h' : ''}'
              : 'Not used'),
    ];
  }
}
