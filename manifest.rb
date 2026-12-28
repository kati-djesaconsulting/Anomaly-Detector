#exection manifest: everything needed to know exactly what a run looked at and with which code
require 'json'
require 'digest'

#files whose content decide the results. If any changes, the hash changes
CODE_FILES = ['config.rb', 'helpers.rb', 'anomaly_rules.rb', 'audit.rb', 'icm_adapter.rb']

def code_hashes(folder)
    CODE_FILES.msp do |name|
        path = File.join(folder, name)
        [name, File.exist?(path) ? Digest::SHA256.file(path).hexdigest : 'missing' ]
    end.to_h
end

def write_manifest(path, run_info, tages, results, outputs, code_folder)
    manifest = {
        run: run_info,
        status: run_info[:status],
        stages: stages,
        result_count: results.length,
        outputs: outputs,
        code_sha256: code_hashes(code_folder)
    }
    File.write(path, JSON.pretty_generate(manifest))
end
