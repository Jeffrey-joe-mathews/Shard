#!/usr/bin/env ruby

$LOAD_PATH.unshift File.join(__dir__, 'lib')

require 'repository'

command = ARGV.shift

case command
when "init"
  Repository.init
when "commit"
  message = ARGV.join(" ")
  Repository.commit(message)
when "log"
  Repository.log
when "checkout"
  commit_id = ARGV.shift
  Repository.checkout(commit_id)
when "destroy"
  Repository.destroy
else
  puts "Unknown command: #{command}"
end
