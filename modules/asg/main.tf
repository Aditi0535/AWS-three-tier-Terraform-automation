data "template_file" "user_data" {
  template = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y apache2
    systemctl start apache2
    systemctl enable apache2
    echo "<h1>Hello from your App Server! Region: ap-south-1</h1>" > /var/www/html/index.html
    echo "<p>Created by Aditi Kharate</p>" >> /var/www/html/index.html
  EOF
}


resource "aws_launch_template" "app_lt" {
  name_prefix   = "${var.project_name}-app-lt" # Private EC2 
  image_id      = "ami-02d26659fd82cf299" # Ubuntu Linux AMI for ap-south-1
  instance_type = "t3.micro"
  key_name      = var.ec2_key_name
  vpc_security_group_ids = [var.app_sg_id]
  user_data              = base64encode(data.template_file.user_data.rendered)
  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${var.project_name}-app-instance" }
  }
}

resource "aws_autoscaling_group" "app_asg" {
  name_prefix         = "${var.project_name}-app-asg"
  vpc_zone_identifier = var.private_subnet_ids
  desired_capacity    = 2
  min_size            = 2
  max_size            = 4
  launch_template {
    id      = aws_launch_template.app_lt.id
    version = "$Latest"
  }
}