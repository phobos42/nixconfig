{ pkgs-unstable, ... }:
let
  portNumber = 11435;
  llama-cpp-cuda = (pkgs-unstable.llama-cpp.override { cudaSupport = true; }).overrideAttrs (old: {
    cmakeFlags =
      builtins.filter
        (flag: builtins.match "-DCMAKE_CUDA_ARCHITECTURES=.*" flag == null)
        old.cmakeFlags
      ++ [ "-DCMAKE_CUDA_ARCHITECTURES=75" ];
  });
in
{
  environment.systemPackages = [
    llama-cpp-cuda
  ];
  services.llama-cpp = {
    package = llama-cpp-cuda;
    enable = true;
   
    port = portNumber;
    modelsDir= "/mnt/storage/llama-cpp";
    extraFlags = [
        # "-ngl" "32"
        # "--numa" "numactl"
        # "--fit"
        "--models-max" "1"
        "--sleep-idle-seconds" "20"
    ];
    modelsPreset = {
      "Gemma4" = {
        hf-repo = "HauhauCS/Gemma4-12B-QAT-Uncensored-HauhauCS-Balanced";
        hf-file = "Gemma4-12B-QAT-Uncensored-HauhauCS-Balanced-Q4_K_M.gguf";        
        alias = "Gemma4-12B-Q4_K_M";
        ctx-size = "64000";
        temp = "0.6";
        top-k = "64";
        top-p = "0.9";
        min-p = "0.05";
        repeat-penalty = "1.1";       
      };
      "Nemotron" = {
        hf-repo = "nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB";
        hf-file = "Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf";
        alias = "Nemotron";
        ctx-size = "128000";
        # temp = "1.0";
        # top-k = "64";
        # top-p = "0.95";
        # min-p = "0.05";
        # repeat-penalty = "1.1";       
      };

    };
  };
  services.traefik-wrapper.service-definitions = builtins.listToAttrs [
    {
      name = "llama";
      value = {
        url = "http://127.0.0.1:${toString portNumber}";
      };
    }
  ];
}
