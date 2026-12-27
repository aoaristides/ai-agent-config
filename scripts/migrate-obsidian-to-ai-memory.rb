#!/usr/bin/env ruby
# frozen_string_literal: true

# One-time migration of existing Obsidian notes through ai-memory's MCP.
# It reads the original vault but never changes it. A dry run is the default.

require 'date'
require 'json'
require 'net/http'
require 'optparse'
require 'uri'
require 'yaml'

options = {
  apply: false, server: 'http://127.0.0.1:49374',
  workspace: 'default', project: 'second-brain'
}
OptionParser.new do |parser|
  parser.on('--source PATH') { |value| options[:source] = File.expand_path(value) }
  parser.on('--server URL') { |value| options[:server] = value }
  parser.on('--token-file PATH') { |value| options[:token_file] = File.expand_path(value) }
  parser.on('--workspace NAME') { |value| options[:workspace] = value }
  parser.on('--project NAME') { |value| options[:project] = value }
  parser.on('--apply') { options[:apply] = true }
end.parse!

abort 'informe --source' unless options[:source] && File.directory?(options[:source])
abort 'informe --token-file para --apply' if options[:apply] && !options[:token_file]

source = options.fetch(:source)
excluded = %w[
  00-indice-mestre.md _protocolo.md
  02-decisoes/2026-09-cofre-obsidian-unico-claude-code-e-codex.md
  02-decisoes/2026-10-um-pipeline-agnostico-para-captura-de-conhecimento.md
].freeze
files = Dir.glob(File.join(source, '**', '*.md')).sort.reject do |path|
  excluded.include?(path.delete_prefix("#{source}/"))
end
relative_paths = files.to_h { |path| [path.delete_prefix("#{source}/"), path] }
stems = Hash.new { |hash, key| hash[key] = [] }
relative_paths.each_key { |path| stems[File.basename(path, '.md')] << path }

errors = []
planned = []
redacted_emails = 0
rewritten_links = 0

files.each do |file|
  relative = file.delete_prefix("#{source}/")
  content = File.read(file, encoding: 'UTF-8')
  match = content.match(/\A---\s*\n(.*?)\n---\s*\n/m)
  unless match
    errors << "#{relative}: frontmatter ausente"
    next
  end
  begin
    metadata = YAML.safe_load(match[1], permitted_classes: [Date, Time], aliases: false)
  rescue Psych::Exception => e
    errors << "#{relative}: frontmatter inválido (#{e.class})"
    next
  end
  unless metadata.is_a?(Hash) && metadata['tipo']
    errors << "#{relative}: tipo ausente"
    next
  end

  body = content[match.end(0)..].lstrip
  body = body.gsub(/\[\[([^\]]+)\]\]/) do |link|
    raw = Regexp.last_match(1)
    name, label = raw.split('|', 2)
    name, anchor = name.split('#', 2)
    if name.empty?
      link
    else
      candidate = "#{name.delete_suffix('.md')}.md"
      resolved = if relative_paths.key?(candidate)
                   candidate
                 elsif relative_paths.key?(File.join(File.dirname(relative), candidate))
                   File.join(File.dirname(relative), candidate)
                 elsif stems[File.basename(candidate, '.md')].size == 1
                   stems[File.basename(candidate, '.md')].first
                 end
      if resolved
        rewritten_links += 1
        "[[#{resolved.delete_suffix('.md')}#{anchor ? "##{anchor}" : ''}#{label ? "|#{label}" : ''}]]"
      else
        errors << "#{relative}: link sem destino único #{name}"
        link
      end
    end
  end
  body = body.gsub(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i) do
    redacted_emails += 1
    '[EMAIL_OCULTO]'
  end
  body = body.gsub('/Users/andersonorione/', '~/')
  unless body.start_with?('# ')
    errors << "#{relative}: corpo sem título H1"
    next
  end
  provenance = %w[tipo projeto status criado atualizado].map do |key|
    "#{key}: #{metadata[key]}" if metadata[key]
  end.compact.join('; ')
  body = body.sub(/\A(# [^\n]+\n)/, "\\1\n> Origem: cofre Obsidian; #{provenance}.\n")
  kind = { 'decisao' => 'decision', 'aprendizado' => 'gotcha',
           'preferencia' => 'rule' }.fetch(metadata['tipo'], 'fact')
  planned << {
    workspace: options.fetch(:workspace), project: options.fetch(:project),
    path: relative, body: body, tags: Array(metadata['tags']).map(&:to_s),
    kind: kind, create_only: true
  }
end

puts "notas elegíveis: #{files.size}; planejadas: #{planned.size}; links reescritos: #{rewritten_links}; e-mails ocultados: #{redacted_emails}; conflitos: #{errors.size}"
errors.each { |error| warn error }
abort 'importação interrompida por conflitos' unless errors.empty?
exit unless options[:apply]

token = File.read(options.fetch(:token_file)).strip
abort 'token vazio' if token.empty?
uri = URI.join("#{options.fetch(:server).delete_suffix('/')}/", 'mcp')
abort 'servidor deve ser loopback HTTP' unless uri.scheme == 'http' && %w[127.0.0.1 localhost ::1].include?(uri.host)

planned.each_with_index do |arguments, index|
  request = Net::HTTP::Post.new(uri)
  request['Content-Type'] = 'application/json'
  request['Accept'] = 'application/json, text/event-stream'
  request['Authorization'] = "Bearer #{token}"
  request.body = JSON.generate(jsonrpc: '2.0', id: index + 1,
                               method: 'tools/call',
                               params: { name: 'memory_write_page', arguments: arguments })
  response = Net::HTTP.start(uri.host, uri.port, open_timeout: 5, read_timeout: 60) do |http|
    http.request(request)
  end
  abort "falha HTTP em #{arguments[:path]}: #{response.code}" unless response.is_a?(Net::HTTPSuccess)
  payload = JSON.parse(response.body)
  abort "falha MCP em #{arguments[:path]}" if payload['error'] || payload.dig('result', 'isError')
  puts "importadas: #{index + 1}/#{planned.size}" if ((index + 1) % 25).zero?
end
puts "importadas: #{planned.size}/#{planned.size}"
