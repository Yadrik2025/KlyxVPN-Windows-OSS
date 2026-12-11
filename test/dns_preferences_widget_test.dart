// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/dns_preferences.dart';
import 'package:klyxvpn_windows/klyx_tracker_card.dart';

void main(){
 testWidgets('pending switches save server preference without active claim',(tester) async{
  var writes=0;
  final p=DnsPreferences((_) async=>{'configured':true,'ads_allowed':true,'trackers_allowed':true,'ads_requested':false,'trackers_requested':false,'enforced':false},
   (_,a,t) async {writes++;return {'configured':true,'ads_allowed':true,'trackers_allowed':true,'ads_requested':a,'trackers_requested':t,'enforced':false};},
   (_,v) async=>throw StateError('unexpected'));
  await p.bind('d1',null);
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:KlyxTrackerCard(allowed:true,adsAllowed:true,preferences:p))));
  expect(find.text('Preferences for future activation. Current DNS is unchanged.'),findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('klyx_tracker_switch')));await tester.pumpAndSettle();
  expect(writes,1);expect(p.trackers,true);expect(p.ads,false);
  await tester.tap(find.byKey(const ValueKey('klyx_dns_ads_switch')));await tester.pumpAndSettle();
  expect(writes,2);expect(p.trackers,true);expect(p.ads,true);
  await tester.pumpWidget(const SizedBox());p.dispose();
 });
}
