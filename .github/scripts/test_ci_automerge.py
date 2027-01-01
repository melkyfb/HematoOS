import unittest
import ci_automerge as gate


class GateTest(unittest.TestCase):
    def test_filters(self):
        self.assertTrue(gate.matches("components/hemofs/foo.blood", "components/**"))
        self.assertFalse(gate.matches("components-other/foo", "components/**"))
        with self.assertRaises(ValueError):
            gate.matches("test", "!test")
        self.assertEqual(gate.required_workflows(["components/hemofs/mutation.blood"]),
                         {"Portable Blood components", "HemoFS ATA journal smoke"})
        self.assertEqual(gate.required_workflows(["platform/native/x86_64/tools/freestanding/process.S"]),
                         {"Native x86-64 prototype", "VirtIO-gpu PCI capability smoke"})

    def test_eligibility(self):
        pr = {"number": 89, "state": "open", "draft": False, "user": {"login": "melkyfb"},
              "head": {"ref": gate.BATCH[89], "repo": {"full_name": gate.REPO}},
              "base": {"ref": "main", "repo": {"full_name": gate.REPO}}}
        self.assertTrue(gate.eligible(pr))
        pr["head"]["repo"]["full_name"] = "someone/fork"
        self.assertFalse(gate.eligible(pr))
        pr["head"]["repo"]["full_name"] = gate.REPO
        pr["number"] = 900
        self.assertFalse(gate.eligible(pr))
        pr["head"]["ref"] = "codex/automerge/explicit"
        self.assertTrue(gate.eligible(pr))
        pr["draft"] = True
        self.assertFalse(gate.eligible(pr))

    def test_all_green(self):
        run = {"name": "CI", "head_sha": "abc", "event": "pull_request", "run_number": 1,
               "run_attempt": 1, "id": 1, "status": "completed", "conclusion": "success"}
        check = {"status": "completed", "conclusion": "success"}
        self.assertTrue(gate.all_green({"CI"}, [run], [check], [], "abc"))
        self.assertFalse(gate.all_green({"CI", "other"}, [run], [check], [], "abc"))
        self.assertFalse(gate.all_green({"CI"}, [run], [], [], "abc"))
        self.assertFalse(gate.all_green({"CI"}, [run], [check], [], "wrong"))
        retry = dict(run, run_attempt=2, status="in_progress", conclusion=None)
        self.assertFalse(gate.all_green({"CI"}, [run, retry], [check], [], "abc"))
        self.assertFalse(gate.all_green({"CI"}, [run], [dict(check, conclusion="failure")], [], "abc"))
        self.assertFalse(gate.all_green({"CI"}, [run], [check], [{"state": "pending"}], "abc"))


if __name__ == "__main__":
    unittest.main()
