// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/plan_display_name.dart';

void main() {
  test('Localized billing plan title: UA, RU, EN, PL, NL', () {
    const name = 'Windows Free · 30 днів';
    expect(
      PlanDisplayName.title(name, const Locale('uk')),
      'Windows Free · 30 днів',
    );
    expect(
      PlanDisplayName.title(name, const Locale('ru')),
      'Windows Free · 30 дней',
    );
    expect(
      PlanDisplayName.title(name, const Locale('en')),
      'Windows Free · 30 days',
    );
    expect(
      PlanDisplayName.title(name, const Locale('pl')),
      'Windows Free · 30 dni',
    );
    expect(
      PlanDisplayName.title(name, const Locale('nl')),
      'Windows Free · 30 dagen',
    );
  });

  test('Billing title already in another language is normalized too', () {
    expect(
      PlanDisplayName.title('Windows Free · 30 дней', const Locale('en')),
      'Windows Free · 30 days',
    );
    expect(
      PlanDisplayName.title('Windows Free · 30 days', const Locale('ru')),
      'Windows Free · 30 дней',
    );
  });

  test('Duration uses correct grammatical form', () {
    expect(PlanDisplayName.duration(1, const Locale('uk')), '1 день');
    expect(PlanDisplayName.duration(2, const Locale('uk')), '2 дні');
    expect(PlanDisplayName.duration(5, const Locale('uk')), '5 днів');
    expect(PlanDisplayName.duration(21, const Locale('ru')), '21 день');
    expect(PlanDisplayName.duration(22, const Locale('ru')), '22 дня');
    expect(PlanDisplayName.duration(30, const Locale('ru')), '30 дней');
    expect(PlanDisplayName.duration(1, const Locale('en')), '1 day');
    expect(PlanDisplayName.duration(30, const Locale('en')), '30 days');
  });

  test('Price plans without a duration suffix keep their names', () {
    expect(
      PlanDisplayName.title('Premium Plus', const Locale('ru')),
      'Premium Plus',
    );
    expect(
      PlanDisplayName.title(
        'Windows Free · 30 днів',
        const Locale('en'),
        durationDays: 60,
      ),
      'Windows Free · 60 days',
    );
  });
}
