// import 'package:flutter/material.dart';

// class DeviceCard extends StatelessWidget {
//   const DeviceCard({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       margin: const EdgeInsets.symmetric(vertical: 6),
//       child: ListTile(
//         leading: Container(
//           width: 40,
//           height: 40,
//           color: Colors.grey[400], // Non-constant value
//         ),
//         title: Text(device['name']), // Display device name
//         subtitle: Text(
//           "Power: ${device['power']} W\nDaily Usage: ${device['usage']} hrs / day\nCost: ${device['cost']} THB/month",
//         ),
//         trailing: IconButton(
//           icon: const Icon(Icons.edit),
//           onPressed: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder:
//                     (context) => edit_page.EditPage(
//                       device: device,
//                     ), // Pass the device data
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
