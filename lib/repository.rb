require 'fileutils'
require 'digest'
require 'json'

class Repository
  ROOT = ".shard"
  BLOB = File.join(ROOT, "blob")
  HEAD = File.join(ROOT, "head")
  COMT = File.join(ROOT, "commit")

  def self.init
    if Dir.exist?(ROOT)
      puts "Repository already initialized with shard"
      return
    end

    Dir.mkdir(ROOT)
    Dir.mkdir(BLOB)
    Dir.mkdir(COMT)

    File.write(HEAD, "")

    puts "Initialized empty Shard repository in #{ROOT}/"
  end

  def self.error_handler(message = "")
    if message.empty?
      # empty message routine here
    else 
      puts "Error: #{message}"
    end
  end

  def self.commit(message)
    unless Dir.exist?(ROOT)
      return self.error_handler("noShard")
    end

    tree = {}

    Dir.children(".").each do |filename| 
      next if filename == "shard.rb" || filename == "lib" || filename == ROOT
      next if File.directory?(filename)
      content = File.read(filename)
      blob_hash = Digest::SHA1.hexdigest(content)

      File.write(File.join(BLOB, blob_hash), content)

      tree[filename] = blob_hash
    end

    parent = File.exist?(HEAD) ? File.read(HEAD).strip : nil

    commit_object = {
      "message" => message,
      "timestamp" => Time.now.to_s,
      "parent" => parent.empty? ? nil : parent,
      "tree" => tree
    }

    commit_json = commit_object.to_json
    commit_hash = Digest::SHA1.hexdigest(commit_json)

    File.write(File.join(COMT, commit_hash), commit_json)
    File.write(HEAD, commit_hash)
  end

  def self.log
    unless Dir.exist?(ROOT)
      return self.error_handler("noShard")
    end

    unless File.exist?(HEAD)
      return self.error_handler("No Commits Made Yet.")
    end

    commit_id = File.read(HEAD).strip
    
    while commit_id and commit_id!= ""
      path = File.join(COMT, commit_id)

      unless File.exist?(path)
        return self.error_handler("Corrupted History!")
      end

      commit = JSON.parse(File.read(path))

      puts "commit: #{commit_id}"
      puts "time: #{commit["timestamp"]}"
      puts "  #{commit["message"]}"
      puts

      commit_id = commit["parent"]

    end
  end
    
  def self.checkout(commit_id)
    path = File.join(COMT, commit_id)

    unless File.exist?(path)
      return self.error_handler("Unknown Commit: #{commit_id}")
    end

    commit = JSON.parse(File.read(path))
    tree = commit["tree"]

    current_files = Dir.children(".")
      .reject{|f| File.directory?(f)}
      .reject{|f| ["shard.rb", "lib", ROOT].include?(f)}

    current_files.each do |f|
      File.delete(f) unless tree.key?(f)
    end

    tree.each do |filename, blob_hash|
      puts "#{filename} #{blob_hash}"
      content = File.read(File.join(BLOB, blob_hash))
      File.write(filename, content)
    end

    # File.write(HEAD, commit_id)
    puts "checked out commit #{commit_id}"

  end

  def self.destroy
    FileUtils.rm_rf(ROOT)
  puts "Shard Successfully Destroyed"
  end
end

