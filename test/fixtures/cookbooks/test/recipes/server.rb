# frozen_string_literal: true

apt_update 'update'

samba_server 'foxtrot' do
  workgroup 'HOME'
  interfaces 'lo 127.0.0.1 enp* eth*'
  hosts_allow '0.0.0.0/0'
  security 'user'
  passdb_backend 'tdbsam'
  socket_options 'TCP_NODELAY SO_RCVBUF=8192 SO_SNDBUF=8192'
  options 'allow dns updates' => 'secure only',
          'allow insecure wide links' => 'no'
end

samba_user 'test_user_1' do
  password 'superawesomepassword'
  comment 'Samba Test User'
  home '/home/test_user_1'
  shell '/bin/bash'
end

samba_user 'test_user_2' do
  password 'anothertopsecretpassword'
  comment 'Samba Test User'
  shell '/bin/bash'
end

samba_share 'first_share' do
  comment 'exported share 1'
  path '/srv/export'
  directory_owner 'root'
  directory_group 'root'
  directory_mode '0750'
  read_list ['test_user_2']
  invalid_users ['nobody']
  guest_ok true
  printable false
  write_list ['test_user_1']
  create_mask '0644'
  directory_mask '0775'
  inherit_permissions true
  hide_unreadable true
  max_connections 15
  veto_files ['*.tmp', '.DS_Store']
end

samba_share 'second_share' do
  comment 'exported share 2'
  path '/srv/export_2'
  guest_ok false
  printable false
  write_list ['test_user_2']
  create_mask '0644'
  directory_mask '0775'
  create_directory 'no'
end

samba_share 'disabled' do
  action :nothing
end

package 'samba-client'
