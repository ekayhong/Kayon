using System.Security.Claims;
using System.Collections.Generic;
using System.Threading.Tasks;
using Kayon.Api.Configurations;
using Kayon.Api.Controllers;
using Kayon.Api.Models;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Moq;
using Xunit;

namespace Kayon.Api.Tests;

#nullable enable

public class NotificationsControllerActionUrlTests
{
    private readonly Mock<INotificationService> _notificationService = new();
    private readonly Mock<IDeviceTokenService> _deviceTokenService = new();
    private readonly Mock<IUserService> _userService = new();
    private readonly Mock<IConfiguration> _configuration = new();
    private readonly INotificationActionUrlValidator _actionUrlValidator = new NotificationActionUrlValidator();

    private NotificationsController BuildController(string userId = "user-1")
    {
        var pushService = new NotificationPushServiceV1(
            Options.Create(new FirebaseSettings()),
            _deviceTokenService.Object,
            Mock.Of<ILogger<NotificationPushServiceV1>>());

        var controller = new NotificationsController(
            _notificationService.Object,
            _deviceTokenService.Object,
            _userService.Object,
            pushService,
            _configuration.Object,
            _actionUrlValidator);

        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, userId)
        };

        controller.ControllerContext = new ControllerContext
        {
            HttpContext = new DefaultHttpContext
            {
                User = new ClaimsPrincipal(new ClaimsIdentity(claims, "TestAuth"))
            }
        };

        return controller;
    }

    [Fact]
    public async Task Create_ReturnsBadRequest_WhenActionUrlIsInvalid()
    {
        var controller = BuildController();
        var request = new CreateNotificationRequest
        {
            Title = "Titre",
            Message = "Message",
            ActionUrl = "mailto:test@example.org"
        };

        var result = await controller.Create(request);

        var badRequest = Assert.IsType<BadRequestObjectResult>(result.Result);
        Assert.Equal(400, badRequest.StatusCode);
    }

    [Fact]
    public async Task Create_NormalizesAliasActionUrl_BeforePersistence()
    {
        var controller = BuildController();
        UserNotification? captured = null;

        _notificationService
            .Setup(s => s.CreateAsync(It.IsAny<UserNotification>()))
            .Callback<UserNotification>(n => captured = n)
            .ReturnsAsync((UserNotification n) => n);

        var request = new CreateNotificationRequest
        {
            Title = "Titre",
            Message = "Message",
            ActionUrl = "/home"
        };

        var result = await controller.Create(request);

        var ok = Assert.IsType<OkObjectResult>(result.Result);
        Assert.Equal(200, ok.StatusCode);
        Assert.NotNull(captured);
        Assert.Equal("/dashboard", captured!.ActionUrl);
    }
}
