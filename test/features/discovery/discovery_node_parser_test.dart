import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nsd/nsd.dart';
import 'package:opensentinel/features/discovery/data/datasources/discovery_node_parser.dart';
import 'package:opensentinel/features/discovery/domain/entities/discovered_node.dart';

void main() {
  group('DiscoveryNodeParser Tests', () {
    test('createUdpBeacon creates valid JSON beacon map', () {
      final beacon = DiscoveryNodeParser.createUdpBeacon(
        nodeId: 'node-101',
        port: 8888,
        isReply: false,
      );

      expect(beacon['type'], 'SENTINEL_BEACON');
      expect(beacon['id'], 'node-101');
      expect(beacon['name'], 'OpenSentinel-node-101');
      expect(beacon['port'], 8888);
      expect(beacon['timestamp'], isNotNull);
    });

    test('createUdpBeacon creates valid reply beacon map', () {
      final reply = DiscoveryNodeParser.createUdpBeacon(
        nodeId: 'node-102',
        port: 9000,
        isReply: true,
      );

      expect(reply['type'], 'SENTINEL_BEACON_REPLY');
      expect(reply['id'], 'node-102');
      expect(reply['port'], 9000);
    });

    test('fromUdpBeacon parses valid beacon correctly', () {
      final json = {
        'type': 'SENTINEL_BEACON',
        'id': 'edge-42',
        'name': 'Backyard Camera',
        'port': 8888,
      };

      final node = DiscoveryNodeParser.fromUdpBeacon(json, '192.168.1.120');

      expect(node, isNotNull);
      expect(node!.id, 'edge-42');
      expect(node.name, 'Backyard Camera');
      expect(node.host, '192.168.1.120');
      expect(node.port, 8888);
      expect(node.protocol, DiscoveryProtocol.udpBroadcast);
      expect(node.isOnline, isTrue);
    });

    test('fromUdpBeacon clamps out-of-range ports to default 8888', () {
      final jsonLow = {
        'type': 'SENTINEL_BEACON',
        'id': 'edge-low',
        'port': -5,
      };
      final nodeLow = DiscoveryNodeParser.fromUdpBeacon(jsonLow, '192.168.1.121');
      expect(nodeLow!.port, 8888);

      final jsonHigh = {
        'type': 'SENTINEL_BEACON',
        'id': 'edge-high',
        'port': 99999,
      };
      final nodeHigh = DiscoveryNodeParser.fromUdpBeacon(jsonHigh, '192.168.1.122');
      expect(nodeHigh!.port, 8888);
    });

    test('fromUdpBeacon returns null for invalid type or missing id', () {
      expect(
        DiscoveryNodeParser.fromUdpBeacon({'type': 'OTHER'}, '192.168.1.1'),
        isNull,
      );
      expect(
        DiscoveryNodeParser.fromUdpBeacon(
          {'type': 'SENTINEL_BEACON'},
          '192.168.1.1',
        ),
        isNull,
      );
    });

    test('buildTxtRecord builds expected UTF-8 byte arrays', () {
      final txt = DiscoveryNodeParser.buildTxtRecord(
        nodeId: 'alpha-1',
        port: 8888,
      );

      expect(txt['id'], isNotNull);
      expect(utf8.decode(txt['id']!), 'alpha-1');
      expect(utf8.decode(txt['name']!), 'OpenSentinel-alpha-1');
      expect(utf8.decode(txt['port']!), '8888');
    });

    test('fromMdnsService parses Service with TXT attributes', () {
      final service = Service(
        name: 'OpenSentinel-node-99',
        type: '_opensentinel._tcp',
        host: '192.168.1.200',
        port: 8888,
        txt: {
          'id': Uint8List.fromList(utf8.encode('node-99')),
          'name': Uint8List.fromList(utf8.encode('Garage Sentinel')),
        },
      );

      final node = DiscoveryNodeParser.fromMdnsService(service);

      expect(node, isNotNull);
      expect(node!.id, 'node-99');
      expect(node.name, 'Garage Sentinel');
      expect(node.host, '192.168.1.200');
      expect(node.port, 8888);
      expect(node.protocol, DiscoveryProtocol.mdns);
    });

    test('fromMdnsService extracts ID from service name pattern if TXT missing', () {
      final service = Service(
        name: 'OpenSentinel-kitchen',
        type: '_opensentinel._tcp',
        host: '192.168.1.201',
        port: 8888,
      );

      final node = DiscoveryNodeParser.fromMdnsService(service);

      expect(node, isNotNull);
      expect(node!.id, 'kitchen');
      expect(node.host, '192.168.1.201');
    });
  });
}
