import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http show get;
import 'package:my_first_app/config/config.dart';
import 'package:my_first_app/model/response/trip_idx_get_res.dart';

class TripPage extends StatefulWidget {
  int idx = 0; 
  TripPage({super.key, required this.idx});

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  String url = '';
  late Future<void> loadData;
  late TripsIdxGetRespones tripIdxGetResponse;

  @override
  void initState() {
    super.initState();
    loadData = loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('รายละเอียดทริป')),
      body: FutureBuilder(
        future: loadData,
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // โหลดเสร็จแล้ว แสดงข้อมูลโดยตรง
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(tripIdxGetResponse.coverimage),
                ),
                const SizedBox(height: 16),
                Text(
                  tripIdxGetResponse.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ประเทศ: ${tripIdxGetResponse.country}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  'ราคา: ${tripIdxGetResponse.price} บาท',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  'ระยะเวลา: ${tripIdxGetResponse.duration} วัน',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  'โซน: ${tripIdxGetResponse.destinationZone}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 16),
                Text(
                  tripIdxGetResponse.detail,
                  style: const TextStyle(fontSize: 16),
                ),
                Padding(
                  padding: const EdgeInsets.all(50.0),
                  child: Center(
                    child: FilledButton(
                      onPressed: () {
                        log('จองเลย!!');
                      },
                      child: const Text('จองเลย!!'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> loadDataAsync() async {
    var config = await Configuration.getConfig();
    url = config['apiEndpoint'];
    var res = await http.get(Uri.parse('$url/trips/${widget.idx}'));
    log(res.body);

    tripIdxGetResponse = tripsIdxGetResponesFromJson(res.body);
  }
}
