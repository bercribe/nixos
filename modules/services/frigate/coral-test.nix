{
  writers,
  python3Packages,
  fetchurl,
  libedgetpu,
}: let
  model = fetchurl {
    url = "https://raw.githubusercontent.com/google-coral/test_data/master/ssd_mobilenet_v2_coco_quant_postprocess_edgetpu.tflite";
    hash = "sha256-uU4tWCIsMvMQYsdgThBIjiq6klmrd0YgOUdqO6RZf+8=";
  };
in
  writers.writePython3Bin "coral-test" {
    libraries = [python3Packages.ai-edge-litert];
    flakeIgnore = ["E501"]; # long lines from store paths
  } ''
    import time
    from ai_edge_litert.interpreter import Interpreter, load_delegate

    delegate = load_delegate("${libedgetpu}/lib/libedgetpu.so.1.0", {"device": "usb"})
    print("delegate loaded")
    interpreter = Interpreter(model_path="${model}", experimental_delegates=[delegate])
    interpreter.allocate_tensors()
    for i in range(5):
        start = time.perf_counter()
        interpreter.invoke()
        print(f"inference {i}: {(time.perf_counter() - start) * 1000:.1f} ms")
  ''
