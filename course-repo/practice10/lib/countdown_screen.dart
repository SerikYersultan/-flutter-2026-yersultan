import 'dart:async';

import 'package:flutter/material.dart';

import 'api/countdown.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen>
    with SingleTickerProviderStateMixin {
  late final Stream<int> _stream = countdown(10);
  late final TabController _tabs;
  int _left = 10;
  late StreamSubscription<int> _sub;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _sub = countdown(10).listen((value) {
      if (!mounted) return;
      setState(() => _left = value);
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    _tabs.dispose();
    super.dispose();
  }

  Widget _number(BuildContext context, int value) => Center(
    child: Text('$value', style: Theme.of(context).textTheme.displayLarge),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Countdown'),
      bottom: TabBar(
        controller: _tabs,
        tabs: const [
          Tab(text: 'StreamBuilder'),
          Tab(text: 'Subscription'),
        ],
      ),
    ),
    body: TabBarView(
      controller: _tabs,
      children: [
        StreamBuilder<int>(
          stream: _stream,
          initialData: 10,
          builder: (context, snapshot) => _number(context, snapshot.data ?? 10),
        ),
        _number(context, _left),
      ],
    ),
  );
}
