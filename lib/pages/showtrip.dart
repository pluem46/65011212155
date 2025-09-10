import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:my_first_app/config/config.dart';
import 'package:http/http.dart' as http;
import 'package:my_first_app/model/response/trip_get_res.dart';
import 'package:my_first_app/pages/trip.dart';
import 'package:my_first_app/pages/profile.dart';

class ShowtripPage extends StatefulWidget {
  int cid = 0;
  ShowtripPage({super.key, required this.cid});

  @override
  State<ShowtripPage> createState() => _ShowtripState();
}

class _ShowtripState extends State<ShowtripPage> {
  String url = '';
  List<TripGetResponse> allTrips = [];
  List<TripGetResponse> tripGetResponse = [];
  late Future<void> loadData;

  @override
  void initState() {
    super.initState();
    loadData = getTrips();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการทริป'),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              if (value == 'logout') {
                Navigator.of(context).popUntil((route) => route.isFirst);
              } else if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ProfilePage(idx: widget.cid)),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                  child: Text('ข้อมูลส่วนตัว'), value: 'profile'),
              const PopupMenuItem(child: Text('ออกจากระบบ'), value: 'logout'),
            ],
          ),
        ],
      ),
      body: FutureBuilder(
        future: loadData,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                // Filter Buttons
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              tripGetResponse = List.from(allTrips);
                            });
                          },
                          child: const Text('ทั้งหมด'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              tripGetResponse = allTrips
                                  .where((t) => t.destinationZone == 'เอเชีย')
                                  .toList();
                            });
                          },
                          child: const Text('เอเชีย'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              tripGetResponse = allTrips
                                  .where((t) => t.destinationZone == 'ยุโรป')
                                  .toList();
                            });
                          },
                          child: const Text('ยุโรป'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              tripGetResponse = allTrips
                                  .where((t) => t.destinationZone == 'อาเซียน')
                                  .toList();
                            });
                          },
                          child: const Text('อาเซียน'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              tripGetResponse = allTrips
                                  .where(
                                      (t) => t.destinationZone == 'ประเทศไทย')
                                  .toList();
                            });
                          },
                          child: const Text('ประเทศไทย'),
                        ),
                      ),
                    ],
                  ),
                ),

                // Trip List
                Expanded(
                  child: ListView.builder(
                    itemCount: tripGetResponse.length,
                    itemBuilder: (context, index) {
                      final trip = tripGetResponse[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  trip.name,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: SizedBox(
                                      width: 150,
                                      height: 150,
                                      child: Image.network(
                                        trip.coverimage,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('ประเทศ ${trip.country}'),
                                      Text('ระยะเวลา ${trip.duration} วัน'),
                                      Text('ราคา ${trip.price} บาท'),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        width: 160,
                                        height: 30,
                                        child: FilledButton(
                                          onPressed: () =>
                                              goToTrip(trip.idx),
                                          child: const Text(
                                            'รายละเอียดเพิ่มเติม',
                                            style: TextStyle(fontSize: 11),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> getTrips() async {
    var config = await Configuration.getConfig();
    url = config['apiEndpoint'];

    var res = await http.get(Uri.parse('$url/trips'));
    tripGetResponse = tripGetResponseFromJson(res.body);
    allTrips = List.from(tripGetResponse); // เก็บสำเนาเต็ม
    setState(() {});
  }

  void goToTrip(int idx) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TripPage(idx: idx)),
    );
  }
}

