resource "aws_launch_template" "bastion_lt" {
  name_prefix   = "${var.project_name}-bastion-lt"
  image_id      = "ami-02d26659fd82cf299" # Ubuntu Linux AMI for ap-south-1
  instance_type = "t3.micro"
  key_name      = var.ec2_key_name
  user_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install mysql-client -y
  EOF
  )
  network_interfaces {
    associate_public_ip_address = true
    security_groups = [var.bastion_sg_id]
  }
  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${var.project_name}-bastion-host" }
  }
}

resource "aws_autoscaling_group" "bastion_asg" {
  name_prefix         = "${var.project_name}-bastion-asg"
  vpc_zone_identifier = var.public_subnet_ids
  desired_capacity    = 2
  min_size            = 2
  max_size            = 2
  launch_template {
    id      = aws_launch_template.bastion_lt.id
    version = "$Latest"
  }
}