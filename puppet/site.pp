package { 'nginx': ensure => installed }
service { 'nginx': ensure => running, enable => true, require => Package['nginx'] }
file { '/var/www/html/index.html': ensure => file, content => "Managed by Puppet\n", require => Package['nginx'] }
