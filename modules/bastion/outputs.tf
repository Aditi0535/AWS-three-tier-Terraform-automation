data "aws_instances" "bastion_hosts" {
  instance_tags = {
    Name = "${var.project_name}-bastion-host"
  }
  instance_state_names = ["running"]
  depends_on = [
    aws_autoscaling_group.bastion_asg
  ]
}

output "bastion_public_ips" {
  description = "A list of public IP addresses for the bastion hosts"
  value       = data.aws_instances.bastion_hosts.public_ips
}