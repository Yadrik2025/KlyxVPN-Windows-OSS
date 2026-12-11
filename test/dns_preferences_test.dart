import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyxvpn_windows/dns_preferences.dart';

Map<String,dynamic> response({bool configured=true,bool ads=false,bool trackers=false,bool aa=true,bool ta=true}) =>
 {'configured':configured,'ads_requested':ads,'trackers_requested':trackers,'ads_allowed':aa,'trackers_allowed':ta,'enforced':false};

void main(){
 test('known legacy migrates once; pending choices stored separately',() async {
  var migrations=0;var writes=0;
  final p=DnsPreferences((_) async=>response(configured:false),
    (_,a,t) async {writes++;return response(ads:a,trackers:t);},
    (_,v) async {migrations++;return response(ads:v,trackers:v);});
  await p.bind('device',true);
  expect(migrations,1);expect(p.ads,true);expect(p.trackers,true);
  await p.change(ads:false);
  expect(writes,1);expect(p.ads,false);expect(p.trackers,true);
  expect(p.state?['enforced'],false);
  p.dispose();
 });
 test('unknown local setting never migrates',() async {
  final p=DnsPreferences((_) async=>response(configured:false),(_,a,t) async=>response(),(_,v) async=>throw StateError('unexpected'));
  await p.bind('device',null);expect(p.failed,false);expect(p.state?['configured'],false);p.dispose();
 });
 test('existing preferences are never overwritten',() async {
  final p=DnsPreferences((_) async=>response(trackers:true),(_,a,t) async=>response(),(_,v) async=>throw StateError('unexpected'));
  await p.bind('device',true);expect(p.trackers,true);expect(p.ads,false);p.dispose();
 });
 test('denied tariff does not issue write',() async {
  var writes=0;final p=DnsPreferences((_) async=>response(ta:false),(_,a,t) async {writes++;return response();},(_,v) async=>response());
  await p.bind('device',null);await p.change(trackers:true);expect(writes,0);p.dispose();
 });
 test('logout discards stale response',() async {
  final wait=Completer<Map<String,dynamic>>();
  final p=DnsPreferences((_)=>wait.future,(_,a,t) async=>response(),(_,v) async=>response());
  final pending=p.bind('device',null);p.clear();wait.complete(response(ads:true));await pending;
  expect(p.state,isNull);expect(p.busy,false);p.dispose();
 });
 test('failed save clears permission and does not show success',() async {
  final p=DnsPreferences((_) async=>response(),(_,a,t) async=>throw StateError('offline'),(_,v) async=>response());
  await p.bind('device',null);await p.change(trackers:true);expect(p.state,isNull);expect(p.failed,true);p.dispose();
 });
}
