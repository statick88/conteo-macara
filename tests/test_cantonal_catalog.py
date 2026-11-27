"""Verify Macará is the only catalog profile shipped by this repository."""
import json
import re
import unittest

from catalog_page import render_loja_page


class MacaraCatalogTest(unittest.TestCase):
    def test_catalog_contains_only_macara(self):
        html = render_loja_page('macara').decode()
        payloads = {key: json.loads(value) for key, value in re.findall(
            r'<script id="([^"]+)" type="application/json">(.*?)</script>', html)}
        self.assertEqual(set(payloads), {'territory-data', 'installation-data', 'canton-media-data'})
        self.assertEqual([item['id'] for item in payloads['territory-data']['cantons']], ['325'])
        self.assertEqual(set(payloads['canton-media-data']), {'325'})

        canton = payloads['territory-data']['cantons'][0]
        self.assertEqual(
            [parish['id'] for parish in canton['parishes']],
            ['5385', '2085', '2145', '5680', '3265'],
        )
        precincts = [
            precinct
            for parish in canton['parishes']
            for precinct in parish['precincts']
        ]
        self.assertEqual(len(precincts), 8)
        self.assertEqual(sum(len(precinct['boards']) for precinct in precincts), 49)

        roster = payloads['installation-data']['roster']
        self.assertEqual(len(roster['mayor']), 5)
        self.assertEqual(len(roster['council-rural']), 3)
        self.assertEqual(len(roster['council']), 2)
        self.assertEqual(set(roster['parish']), {'2085', '2145', '3265'})
        self.assertTrue(all(len(slates) == 4 for slates in roster['parish'].values()))
        self.assertEqual(
            sum(len(slate['members']) for slates in roster['parish'].values() for slate in slates),
            60,
        )

        self.assertEqual(html.count('data:image/jpeg;base64,'), 45)
        self.assertNotIn('JAIRO MONTAÑO ARMIJOS', html)
        self.assertNotIn('<option value="province">', html)

    def test_foreign_profile_is_rejected(self):
        with self.assertRaisesRegex(ValueError, 'Unsupported canton profile'):
            render_loja_page('saraguro')
