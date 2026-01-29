require 'xcodeproj'

project_path = 'OhMyTerminal.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Name of the target to add files to
target_name = 'OhMyTerminal'
target = project.targets.find { |t| t.name == target_name }

if target.nil?
  puts "Error: Target '#{target_name}' not found."
  exit 1
end

# The root group usually corresponding to the folder 'OhMyTerminal'
root_group = project.main_group.children.find { |c| c.isa == 'PBXGroup' && (c.name == 'OhMyTerminal' || c.path == 'OhMyTerminal') }

if root_group.nil?
  puts "Creating 'OhMyTerminal' group..."
  root_group = project.main_group.new_group('OhMyTerminal', 'OhMyTerminal')
end

# List of folders to add (relative to the group's path)
folders_to_add = ['App', 'Core', 'Features', 'Utils']

# Helper to recursively add files
def add_files_to_group(project, target, parent_group, directory_path)
  Dir.glob(File.join(directory_path, '*')).each do |entry|
    next if entry =~ /^\./ # Skip hidden files
    
    name = File.basename(entry)
    
    if File.directory?(entry)
      # Create or find subgroup
      new_group = parent_group.children.find { |c| c.isa == 'PBXGroup' && (c.name == name || c.path == name) }
      if new_group.nil?
        new_group = parent_group.new_group(name, name)
      end
      
      add_files_to_group(project, target, new_group, entry)
    elsif entry.end_with?('.swift')
      # Find or create file reference
      file_ref = parent_group.files.find { |f| f.path == name }
      if file_ref.nil?
        file_ref = parent_group.new_reference(name)
      end
      
      # Add to build target if not already there
      unless target.source_build_phase.files_references.include?(file_ref)
        target.add_file_references([file_ref])
        puts "Added: #{name}"
      end
    end
  end
end

puts "Adding files to project..."

folders_to_add.each do |folder|
  full_path = File.join('OhMyTerminal', folder)
  
  if Dir.exist?(full_path)
    # Find or create the group for this top-level folder
    group = root_group.children.find { |c| c.isa == 'PBXGroup' && (c.name == folder || c.path == folder) }
    if group.nil?
      group = root_group.new_group(folder, folder)
    end
    
    add_files_to_group(project, target, group, full_path)
  else
    puts "Warning: Folder #{full_path} not found on disk."
  end
end

# Clean up missing files in the root group
puts "Cleaning up missing files..."
root_group.files.each do |file_ref|
  unless File.exist?(file_ref.real_path)
    puts "Removing missing file reference: #{file_ref.path}"
    target.source_build_phase.remove_file_reference(file_ref)
    file_ref.remove_from_project
  end
end

project.save
puts "Project file updated successfully."
