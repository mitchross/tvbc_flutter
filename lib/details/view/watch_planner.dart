import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/showdetails_cubit.dart';
import '../evening_plan.dart';

const amber = Color(0xffffbf59);
const _soft = Color(0xffb8b9c3);
const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday'
];

String _date(BuildContext context, DateTime day) =>
    MaterialLocalizations.of(context).formatMediumDate(day);

class WatchPlanner extends StatefulWidget {
  const WatchPlanner(this.details, {super.key});
  final ShowdetailsState details;

  @override
  State<WatchPlanner> createState() => _WatchPlannerState();
}

class _WatchPlannerState extends State<WatchPlanner> {
  bool whole = true;
  Map<int, int> overrides = {};
  DateTime? deadline;

  Future<void> _edit() async {
    final settings = await showModalBottomSheet<_Settings>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _WeekEditor((
        minutes: widget.details.dailyMinutes,
        overrides: overrides,
        deadline: deadline
      )),
    );
    if (!mounted || settings == null) return;
    context.read<ShowdetailsCubit>().setDailyMinutes(settings.minutes);
    setState(() {
      overrides = settings.overrides;
      deadline = settings.deadline;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.details;
    if (!state.canPlan) return const SizedBox.shrink();
    final today = DateTime.now();
    EveningPlan plan(bool whole) => EveningPlan.build(state.episodes,
        start: today,
        dailyMinutes: state.dailyMinutes,
        overrides: overrides,
        whole: whole);
    final credits = plan(true);
    final clock = plan(false);
    final active = whole ? credits : clock;
    final first = active.nights.firstOrNull;
    final finish = active.finish;
    final blocked = active.blockedBy;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(
            child: Text('Your evenings',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
        TextButton.icon(
          icon: const Icon(Icons.tune_rounded, size: 19),
          label: Text(overrides.isEmpty ? 'Edit week' : 'Custom week'),
          onPressed: _edit,
        ),
      ]),
      Row(children: [
        TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: _edit,
          child: Text('${state.dailyMinutes} min',
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        ),
        Expanded(
            child: Slider(
          value: state.dailyMinutes.clamp(15, 180).toDouble(),
          min: 15,
          max: 180,
          divisions: 33,
          label: '${state.dailyMinutes} min',
          semanticFormatterCallback: (v) => '${v.round()} minutes per evening',
          onChanged: (v) =>
              context.read<ShowdetailsCubit>().setDailyMinutes(v.round()),
        )),
      ]),
      for (final option in [false, true])
        _Mode(
          selected: option == whole,
          label: option ? 'Stop at the credits' : 'Stop at the clock',
          plan: option ? credits : clock,
          onTap: () => setState(() => whole = option),
        ),
      const SizedBox(height: 16),
      if (first != null) ...[
        Row(children: [
          Expanded(
              child: Text(
                  DateUtils.isSameDay(first.date, today)
                      ? 'Tonight'
                      : 'Next · ${_date(context, first.date)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 19))),
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) =>
                  _Schedule(active, whole: whole, deadline: deadline),
            )),
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            label: const Text('Schedule'),
          ),
        ]),
        for (final segment in first.segments.take(2)) _SegmentRow(segment),
        if (first.segments.length > 2)
          Text('+ ${first.segments.length - 2} more',
              style: const TextStyle(color: _soft)),
      ],
      if (blocked != null)
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
                'S${blocked.season} E${blocked.number} needs ${blocked.minutes} min in one evening. '
                'Increase a night’s budget or stop at the clock.',
                style: const TextStyle(color: amber))),
      if (finish != null) ...[
        const SizedBox(height: 8),
        Text(_finishText(context, finish, deadline),
            style: TextStyle(
                color: deadline != null && finish.isAfter(deadline!)
                    ? amber
                    : _soft)),
      ],
    ]);
  }
}

String _finishText(BuildContext context, DateTime finish, DateTime? deadline) {
  final date = MaterialLocalizations.of(context).formatShortDate(finish);
  if (deadline == null) return 'Finish $date';
  final target = MaterialLocalizations.of(context).formatShortDate(deadline);
  return 'Finish $date · ${finish.isAfter(deadline) ? "Past" : "Meets"} your $target goal';
}

class _Mode extends StatelessWidget {
  const _Mode(
      {required this.selected,
      required this.label,
      required this.plan,
      required this.onTap});
  final bool selected;
  final String label;
  final EveningPlan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = plan.nights.length;
    final result = plan.blockedBy == null
        ? '$count ${count == 1 ? "night" : "nights"}'
        : 'Too short';
    return Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? const Color(0xff30271a) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(children: [
                Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected ? amber : _soft,
                    size: 20),
                const SizedBox(width: 10),
                Expanded(
                    flex: 2,
                    child: Text(label,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400))),
                const SizedBox(width: 8),
                Flexible(
                    child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(result,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                                color: selected ? amber : _soft,
                                fontWeight: FontWeight.w700,
                                fontSize: 16)))),
              ]),
            ),
          ),
        ));
  }
}

class _SegmentRow extends StatelessWidget {
  const _SegmentRow(this.segment);
  final Segment segment;

  @override
  Widget build(BuildContext context) {
    final ep = segment.episode;
    final label = [
      'S${ep.season} E${ep.number}',
      if (ep.name?.isNotEmpty == true) ep.name,
    ].join('  ·  ');
    final position = [
      if (segment.from > 0) 'Resume at ${segment.from} min',
      if (segment.to < ep.minutes) 'Pause at ${segment.to} min',
    ];
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500)),
                if (position.isNotEmpty)
                  Text(position.join(' · '),
                      style: const TextStyle(color: _soft)),
              ])),
          const SizedBox(width: 10),
          Text('${segment.to - segment.from} min',
              style:
                  const TextStyle(color: amber, fontWeight: FontWeight.w600)),
        ]));
  }
}

class _Schedule extends StatelessWidget {
  const _Schedule(this.plan, {required this.whole, required this.deadline});
  final EveningPlan plan;
  final bool whole;
  final DateTime? deadline;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(whole ? 'Stop at the credits' : 'Stop at the clock')),
      body: SafeArea(
          child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        itemCount: plan.nights.length + 1,
        separatorBuilder: (_, __) =>
            const Divider(height: 32, color: Colors.white12),
        itemBuilder: (context, i) {
          if (i == 0) {
            final finish = plan.finish;
            return Text(
                finish == null
                    ? 'Partial schedule · a longer evening is needed'
                    : _finishText(context, finish, deadline),
                style: const TextStyle(color: amber, fontSize: 16));
          }
          final night = plan.nights[i - 1];
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_date(context, night.date)}  ·  ${night.minutes} min',
                    style: const TextStyle(
                        color: _soft, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                for (final s in night.segments) _SegmentRow(s),
              ]);
        },
      )),
    );
  }
}

typedef _Settings = ({
  int minutes,
  Map<int, int> overrides,
  DateTime? deadline
});

class _WeekEditor extends StatefulWidget {
  const _WeekEditor(this.settings);
  final _Settings settings;
  @override
  State<_WeekEditor> createState() => _WeekEditorState();
}

class _WeekEditorState extends State<_WeekEditor> {
  late int minutes = widget.settings.minutes;
  late final overrides = Map.of(widget.settings.overrides);
  late DateTime? deadline = widget.settings.deadline;

  @override
  Widget build(BuildContext context) {
    final enabled = overrides.values.where((v) => v == 0).length < 7;
    return SafeArea(
        child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Plan your week',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: minutes.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Usual minutes per night',
                  border: OutlineInputBorder(),
                  helperText:
                      'Custom nights stay fixed when you move the slider.'),
              autovalidateMode: AutovalidateMode.always,
              validator: (_) => minutes > 0 && minutes <= 1440
                  ? null
                  : 'Enter 1 to 1440 minutes',
              onChanged: (text) =>
                  setState(() => minutes = int.tryParse(text) ?? 0),
            ),
            for (int i = 1; i <= 7; i++)
              Row(children: [
                Expanded(child: Text(_weekdays[i - 1])),
                DropdownButton<int>(
                  value: overrides[i] ?? -1,
                  items: [
                    const DropdownMenuItem(value: -1, child: Text('Usual')),
                    const DropdownMenuItem(value: 0, child: Text('Off')),
                    for (final n in [15, 30, 45, 60, 90, 120, 150, 180, 240])
                      DropdownMenuItem(value: n, child: Text('$n min')),
                  ],
                  onChanged: (value) => setState(() {
                    if (value == null || value == -1) {
                      overrides.remove(i);
                    } else {
                      overrides[i] = value;
                    }
                  }),
                ),
              ]),
            if (!enabled)
              const Text('Choose at least one evening.',
                  style: TextStyle(color: amber)),
            Row(children: [
              Expanded(
                  child: TextButton.icon(
                icon: const Icon(Icons.event_outlined),
                label: Text(deadline == null
                    ? 'Set finish goal'
                    : 'Finish by ${_date(context, deadline!)}'),
                onPressed: () async {
                  final now = DateTime.now();
                  final date = await showDatePicker(
                      context: context,
                      firstDate: now,
                      lastDate: DateTime(now.year + 10, 12, 31),
                      initialDate: deadline == null || deadline!.isBefore(now)
                          ? now
                          : deadline);
                  if (mounted && date != null) setState(() => deadline = date);
                },
              )),
              if (deadline != null)
                IconButton(
                    onPressed: () => setState(() => deadline = null),
                    icon: const Icon(Icons.close),
                    tooltip: 'Remove finish goal'),
            ]),
            FilledButton(
                onPressed: !enabled || minutes <= 0 || minutes > 1440
                    ? null
                    : () => Navigator.pop(context, (
                          minutes: minutes,
                          overrides: overrides,
                          deadline: deadline
                        )),
                child: const Text('Apply schedule')),
          ]),
    ));
  }
}
