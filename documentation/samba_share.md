# `samba_share`

Creates shares for use with Samba

## Properties

| Name             | Type            | Default                                                       | Description                                                                                                      |
| ---------------- | --------------- | ------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| share_name       | `String`        |                                                               | The name of the share                                                                                            |
| comment          | `String`        |                                                               | Comment `string` to associate with the new share                                                                 |
| path             | `String`        |                                                               | Path to directory to share                                                                                       |
| valid_users      | String, Array   |                                                               | Allowed users                                                                                                    |
| force_group      | `String`        |                                                               | Force ownership of files on the share to specified group                                                         |
| force_user       | `String`        |                                                               | Force ownership of files on the share to specified user                                                          |
| browseable       | `true`, `false` | `true`                                                        | Controls whether this share is seen in the list of available shares in a net view and in the browse list         |
| guest_ok         | `true`, `false` | `false`                                                       | Allow anoymous access to the share                                                                               |
| printable        | `String`        | `false`                                                       | If set to yes, then clients may open, write to and submit spool files on the directory specified for the service |
| write_list,      | `Array`         |                                                               | An array of Unix users allowed to write to the share                                                             |
| create_mask      | `String`        | `'0744'`                                                      | Create mask for directory                                                                                        |
| directory_mask,  | `String`        | `'0755'`                                                      | Mask for directory                                                                                               |
| read_only        | `true`, `false` | `false`                                                       | Whether files on the share are writeable                                                                         |
| create_directory | `true`, `false` | `true`                                                        | Whether to create the new share directory on disk                                                                |
| options          | `Hash`          | `{}`                                                          | A hash of extra options to pass to the configuration file                                                        |
| config_file      | `String`        | `'/opt/local/etc/samba/smb.conf'` or  `'/etc/samba/smb.conf'` | Path to the samba configuration file                                                                             |

## Examples

```ruby
samba_share 'company-x' do
  comment 'Shared fiels for company X'
  guest_ok false
  write_list %w(dave bob)
  read_only false
  valid_users 'dave bob'
  options  {
    'inherit permissions' => true
  }
  path '/srv/company_x'
end

```

## Directory and membership controls

Directory creation requires an absolute path. Use `create_directory false`
for externally managed directories or special shares such as homes.
The strings no and false also disable creation. The optional
`directory_owner`, `directory_group` and octal `directory_mode` properties
manage the share directory itself. The separate `directory_mask` applies
to new client directories.

The `valid_users`, `invalid_users` and `read_list` properties accept a string
or an array of names. Unset directives are omitted so Samba can inherit
global defaults.

```ruby
samba_share 'reports' do
  path '/srv/reports'
  directory_owner 'root'
  directory_group 'reports'
  directory_mode '0750'
  valid_users ['@reports', 'auditor']
  read_list ['auditor']
  invalid_users ['guest']
end
```

## Share policies

The server omits shares declared with `action :nothing`. Active shares
inherit Samba defaults when these properties are unset.

- `hide_unreadable` hides files a client cannot read from directory listings.
- `inherit_permissions` makes new files and directories inherit permissions
  from their parent instead of applying the share's create and directory masks.
- `max_connections` sets the simultaneous connection limit. Zero removes the limit.
- `veto_files` takes an array of file name patterns to hide and block.
  Supply individual patterns without slash delimiters.

Explicit entries in `options` take precedence over the corresponding properties.

```ruby
samba_share 'documents' do
  path '/srv/documents'
  hide_unreadable true
  inherit_permissions false
  max_connections 15
  veto_files ['*.tmp', '.DS_Store']
end
```
