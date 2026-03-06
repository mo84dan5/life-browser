AdminUser.find_or_create_by!(id: 1) do |admin|
  admin.password = ENV.fetch("ADMIN_PASSWORD", "changeme")
end

puts "Admin user created (password: #{ENV.fetch('ADMIN_PASSWORD', 'changeme')})"
