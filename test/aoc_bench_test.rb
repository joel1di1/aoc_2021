# frozen_string_literal: true

require 'minitest/autorun'
load File.expand_path('../bin/aoc-bench', __dir__)

class AocBenchTest < Minitest::Test
  HTML = <<~HTML
    <main><article class="day-desc"><h2>--- Day 7: Test ---</h2><p>Count &lt;things&gt;:</p>
    <pre><code>1 2
    3 4
    </code></pre></article>
    <p>Your puzzle answer was <code>4242</code>.</p>
    <article class="day-desc"><h2 id="part2">--- Part Two ---</h2><p>Now <em>more</em>.</p></article>
    <p>Your puzzle answer was <code>9999</code>.</p></main>
  HTML

  def test_problem_keeps_text_and_examples_but_not_answers
    text = AocBench.html_to_problem(HTML)
    assert_includes text, 'Count <things>:'
    assert_includes text, "```\n1 2\n3 4\n```"
    assert_includes text, '## --- Part Two ---'
    refute_match(/4242|9999/, text)
  end

  def test_host_allowlist
    assert AocBench.host_allowed?('api.anthropic.com', %w[anthropic.com])
    refute AocBench.host_allowed?('evilanthropic.com', %w[anthropic.com])
    refute AocBench.host_allowed?('adventofcode.com', %w[anthropic.com])
  end

  def test_sandbox_blocks_repo_reads_and_network
    Dir.mktmpdir do |dir|
      profile = File.join(dir, 'p.sb')
      File.write(profile, AocBench.sandbox_profile)
      sandboxed = ->(*cmd) { system('sandbox-exec', '-f', profile, *cmd, chdir: dir, out: File::NULL, err: File::NULL) }
      assert sandboxed.call('cat', '/etc/hosts'), 'sandbox should allow normal reads'
      refute sandboxed.call('cat', File.join(AocBench::REPO, 'README.md'))
      refute sandboxed.call('git', '-C', AocBench::REPO, 'log', '-1')
      refute sandboxed.call('curl', '-sS', '--max-time', '5', 'https://example.com')
      proxy = AocBench.start_proxy(%w[example.com])
      via = ->(t) { sandboxed.call('curl', '-sS', '--max-time', '10', '-x', "http://127.0.0.1:#{proxy.addr[1]}", t) }
      assert via.call('https://example.com'), 'allowed host should pass through the proxy'
      refute via.call('https://adventofcode.com')
    ensure
      proxy&.close
    end
  end

  def test_proxy_blocks_unlisted_hosts
    proxy = AocBench.start_proxy(%w[example.com])
    url = "http://127.0.0.1:#{proxy.addr[1]}"
    curl = ->(target) { system('curl', '-sS', '--max-time', '10', '-o', File::NULL, '-x', url, target, err: File::NULL) }
    assert curl.call('https://example.com')
    refute curl.call('https://adventofcode.com')
  ensure
    proxy&.close
  end
end
