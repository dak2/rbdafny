# frozen_string_literal: true

require "tmpdir"
require "timeout"

module RbDafny
  Result = Struct.new(:status, :output, keyword_init: true) do
    def success?
      status == :verified
    end
  end

  module_function

  def verify(source, **options)
    Dir.mktmpdir("dafny-source") do |dir|
      path = File.join(dir, "model.dfy")
      File.write(path, source)
      verify_file(path, **options)
    end
  end

  def verify_file(path, timeout: 60)
    path = File.expand_path(path)
    raise ArgumentError, "timeout must be positive" unless timeout.is_a?(Numeric) && timeout.positive?
    raise ArgumentError, "expected a .dfy file" unless File.extname(path) == ".dfy"

    Dir.mktmpdir("dafny-results") do |dir|
      code, output = execute([ENV.fetch("DAFNY", "dafny"), "verify", path], dir, timeout)
      status = case code
               when 0
                 output.match?(/finished with [1-9]\d* verified, 0 errors?\b/) ? :verified : :inconclusive
               when 4 then :unverified
               else :error
               end
      Result.new(status: status, output: output)
    end
  rescue Timeout::Error
    Result.new(status: :timeout, output: "Exceeded #{timeout}s")
  rescue SystemCallError => e
    Result.new(status: :error, output: e.message)
  end

  def execute(args, dir, seconds)
    log = File.join(dir, "output")
    pid = Process.spawn(*args, in: File::NULL, out: log, err: [:child, :out], pgroup: true)
    begin
      _, status = Timeout.timeout(seconds) { Process.wait2(pid) }
    rescue Timeout::Error
      # Stop solver children as well as the CLI.
      begin
        Process.kill("KILL", -pid)
      rescue Errno::ESRCH
        # The process group already exited.
      end
      begin
        Process.wait(pid)
      rescue Errno::ECHILD
        # wait2 already reaped the child.
      end
      raise
    end
    [status.exitstatus, File.read(log).scrub]
  end

  private_class_method :execute
end
