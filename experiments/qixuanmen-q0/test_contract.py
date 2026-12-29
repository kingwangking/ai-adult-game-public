"""Small invariants about the Qixuanmen source cutoff and prompt assembly."""
import json
import sys
from pathlib import Path
import unittest
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
from run import system_for

class SnapshotContract(unittest.TestCase):
    def setUp(self):
        self.source=json.loads((HERE/"snapshot.json").read_text(encoding="utf-8"))
        self.world=self.source["world"]
        self.roles=self.source["characters"]
    def test_precise_chapter_cutoff(self):
        self.assertEqual(self.source["source"]["book_id"],"BOOK-FRM")
        self.assertEqual(self.source["source"]["primary_chapters"],["CH0004","CH0005","CH0006"])
        self.assertIn("之前",self.source["source"]["cutoff"])
    def test_no_future_chapter_spoilers_in_agent_context(self):
        for key,role in self.roles.items():
            prompt=system_for(self.world,role)
            for term in ("象甲功","神秘小瓶","夺舍","长春功","炼成第一层"):
                self.assertNotIn(term,prompt,f"{key} saw a future element")
            self.assertNotIn("future_crosscheck_only",prompt)
            self.assertNotIn("not_confirmed_here",prompt)
            self.assertIn(role["name"],prompt)
    def test_private_roles_are_scoped(self):
        for key,role in self.roles.items():
            prompt=system_for(self.world,role)
            self.assertIn(role["identity"],prompt)
            for other,otherrole in self.roles.items():
                if other==key:continue
                for item in otherrole["direct_experience"]:
                    if item not in self.world["confirmed_public"]:
                        self.assertNotIn(item,prompt)
    def test_no_world_change_action_in_view(self):
        for key,role in self.roles.items():
            prompt=system_for(self.world,role)
            self.assertIn("仅对话",prompt)
            self.assertNotIn("写入世界",prompt)
if __name__=="__main__":
    unittest.main()
