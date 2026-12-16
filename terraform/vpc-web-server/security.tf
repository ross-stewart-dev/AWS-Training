resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "Web server: HTTP from my IP only"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "web-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "http_from_me" {
  security_group_id = aws_security_group.web.id
  description       = "HTTP from my IP"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = var.my_ip_cidr
}

# Accepted risk: package mirrors (archive.ubuntu.com and others) have many,
# changing IPs, so egress is limited to TCP 80/443 rather than specific hosts.
#trivy:ignore:AWS-0104
resource "aws_vpc_security_group_egress_rule" "http_out" {
  security_group_id = aws_security_group.web.id
  description       = "HTTP to package mirrors"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# Accepted risk: package mirrors (archive.ubuntu.com and others) have many,
# changing IPs, so egress is limited to TCP 80/443 rather than specific hosts.
#trivy:ignore:AWS-0104
resource "aws_vpc_security_group_egress_rule" "https_out" {
  security_group_id = aws_security_group.web.id
  description       = "HTTPS to package mirrors"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}