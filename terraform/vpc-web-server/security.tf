resource "aws_security_group" "web" {
  name        = "web-web-sg"
  description = "Web server: HTTP from my IP only"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "web-web-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "http_from_me" {
  security_group_id = aws_security_group.web.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = var.my_ip_cidr
}

resource "aws_vpc_security_group_egress_rule" "all_out" {
  security_group_id = aws_security_group.web.id
  description       = "Allow all outbound (package installs)"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}