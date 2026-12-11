// Read-only host test using the actual AOSP Edify parser/evaluator sources.
#include <fstream>
#include <iostream>
#include <iterator>
#include <map>
#include <memory>
#include <string>
#include <vector>
#include "edify/expr.h"

static std::map<std::string, std::string> properties, files;
static int calls = 0;

static Value* ReadMock(const char* name, State* state,
                       const std::vector<std::unique_ptr<Expr>>& argv) {
  std::vector<std::string> args;
  if (!ReadArgs(state, argv, &args) || args.size() != 1) return nullptr;
  ++calls;
  auto& values = std::string(name) == "getprop" ? properties : files;
  return StringValue(values[args[0]]);
}

static Value* NeverRun(const char*, State*, const std::vector<std::unique_ptr<Expr>>&) {
  std::cerr << "Unexpected execution beyond readonly guards\n";
  std::abort();
}

static bool Run(const std::string& script, const std::string& label, bool expected) {
  std::unique_ptr<Expr> root;
  int errors = 0;
  int parse = ParseString(script, &root, &errors);
  if (parse || errors || !root) {
    std::cerr << label << ": parse failed " << parse << " / " << errors << "\n";
    return false;
  }
  State state(script, nullptr);
  std::string result;
  // AOSP assert() deliberately returns an empty STRING on successful evaluation.
  bool accepted = Evaluate(&state, root, &result) && state.errmsg.empty();
  if (accepted != expected) {
    std::cerr << label << ": unexpected result " << accepted << " " << state.errmsg;
    return false;
  }
  std::cout << label << ": " << (accepted ? "ACCEPT" : "REJECT") << " PASS\n";
  return true;
}

int main(int argc, char** argv) {
  if (argc != 3) return 2;
  RegisterBuiltins();
  RegisterFunction("getprop", ReadMock);
  RegisterFunction("read_file", ReadMock);
  for (const auto& name : {"ui_print", "package_extract_dir", "set_metadata_recursive", "run_program", "show_progress", "block_image_update", "package_extract_file", "set_progress"})
    RegisterFunction(name, NeverRun);
  std::ifstream guard_in(argv[1]), full_in(argv[2]);
  std::string guard((std::istreambuf_iterator<char>(guard_in)), {});
  std::string full((std::istreambuf_iterator<char>(full_in)), {});
  std::unique_ptr<Expr> full_tree;
  int errors = 0;
  if (ParseString(full, &full_tree, &errors) || errors || !full_tree) return 3;
  std::cout << "full updater script: source parser PASS (never evaluated)\n";
  files = {{"/sys/class/block/mmcblk0p53/size", "6291456\n"},
           {"/sys/class/block/mmcblk0p52/size", "532480\n"},
           {"/sys/class/block/mmcblk0p37/size", "69632\n"}};
  bool ok = true;
  properties = {{"ro.product.device", "talkman"}};
  ok &= Run(guard, "original talkman device", true);
  properties = {{"ro.build.product", "talkman"}};
  ok &= Run(guard, "original talkman build product", true);
  properties = {{"ro.product.device", "bullhead"}, {"ro.build.product", "bullhead"}, {"ro.product.model", "Lumia 950"}};
  ok &= Run(guard, "measured Lumia 950 TWRP tuple", true);
  properties["ro.product.model"] = "Nexus 5X";
  ok &= Run(guard, "real bullhead Nexus 5X rejected", false);
  properties["ro.product.model"] = "Lumia_950";
  ok &= Run(guard, "underscore model rejected", false);
  properties["ro.product.model"] = "Lumia 950";
  properties["ro.build.product"] = "other";
  ok &= Run(guard, "mismatched recovery tuple rejected", false);
  properties = {{"ro.product.device", "other"}, {"ro.build.product", "other"}, {"ro.product.model", "Lumia 950"}};
  ok &= Run(guard, "unrelated device with model rejected", false);
  properties = {{"ro.product.device", "bullhead"}, {"ro.build.product", "bullhead"}, {"ro.product.model", "Lumia 950"}};
  std::vector<std::string> file_paths;
  for (const auto& pair : files) file_paths.push_back(pair.first);
  for (const auto& path : file_paths) {
    std::string saved = files[path];
    files[path] = "0\n";
    ok &= Run(guard, path + " wrong size", false);
    files.erase(path);
    ok &= Run(guard, path + " unreadable", false);
    files[path] = saved;
  }
  return ok ? 0 : 1;
}
