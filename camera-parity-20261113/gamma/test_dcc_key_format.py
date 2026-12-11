"""Private DCC integer-key formatter contract, no floating point or OS shim."""
import unittest
from dcc_key_format import format_dcc_key
class KeyFormat(unittest.TestCase):
 def test_original_observed_key(self):
  self.assertEqual(format_dcc_key(b'iVST.iVSTSlopes[%d].iNumOfTotalGains',iter([0]).__next__,100),b'iVST.iVSTSlopes[0].iNumOfTotalGains')
 def test_nested_indices(self):
  self.assertEqual(format_dcc_key(b'array[%d][%d]',iter([5,12]).__next__,32),b'array[5][12]')
 def test_windows_int32_domain(self):
  self.assertEqual(format_dcc_key(b'%d,%d,%d',iter([0xffffffff,0x80000000,0x7fffffff]).__next__,40),b'-1,-2147483648,2147483647')
 def test_literal_percent(self):
  self.assertEqual(format_dcc_key(b'100%%.%d',iter([7]).__next__,8),b'100%.7')
 def test_capacity_includes_null(self):
  self.assertEqual(format_dcc_key(b'%d',iter([1]).__next__,2),b'1')
  with self.assertRaises(BufferError):format_dcc_key(b'%d',iter([1]).__next__,1)
 def test_unsupported_is_rejected(self):
  for pattern in [b'%f',b'%s',b'%08x',b'%n',b'%',b'\xff']:
   with self.assertRaises(ValueError):format_dcc_key(pattern,iter([1]).__next__,100)
if __name__=='__main__':unittest.main()
