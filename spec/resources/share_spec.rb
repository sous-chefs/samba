# frozen_string_literal: true

require 'spec_helper'

describe 'samba_share' do
  step_into :samba_server, :samba_share
  platform 'ubuntu', '22.04'

  context 'managed directory' do
    recipe do
      samba_server 'test'
      samba_share 'reports' do
        path '/srv/reports'
        directory_owner 'owner'
        directory_group 'team'
        directory_mode '0750'
        valid_users %w(editor auditor)
        read_list %w(auditor viewer)
        invalid_users ['guest']
      end
    end

    let(:config) { '/etc/samba/smb.conf' }
    it { is_expected.to create_directory('/srv/reports').with(owner: 'owner', group: 'team', mode: '0750') }
    it { is_expected.to render_file(config).with_content('valid users = editor,auditor') }
    it { is_expected.to render_file(config).with_content('read list = auditor,viewer') }
    it { is_expected.to render_file(config).with_content('invalid users = guest') }
    it { is_expected.not_to render_file(config).with_content('force user =') }
  end

  context 'externally managed path' do
    recipe do
      samba_share 'external' do
        path '/mnt/external'
        create_directory 'no'
      end
    end

    it { is_expected.not_to create_directory('/mnt/external') }
  end

  context 'missing path' do
    recipe { samba_share 'invalid' }
    it { expect { chef_run }.to raise_error(ArgumentError, /absolute share path/) }
  end
end
