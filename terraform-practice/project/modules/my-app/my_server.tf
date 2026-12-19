resource "aws_instance" "my_app_server" {
    ami = var.ami
    instance_type = var.instance_type

    # Require IMDSv2 tokens and encrypt the root volume
    metadata_options {
        http_endpoint = "enabled"
        http_tokens   = "required"
    }
    root_block_device {
        encrypted = true
    }

    tags = {
        Name = "${var.my_enviroment}-my-app-server"
    }
    depends_on = [ aws_s3_bucket.my_app_bucket, aws_dynamodb_table.my_app_table ]
}